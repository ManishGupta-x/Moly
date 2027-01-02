package app.moly.moly.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.glance.GlanceId
import androidx.glance.LocalSize
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.updateAll
import app.moly.moly.MainActivity
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch

// Both names are how home screens remember placed widgets. They must stay.
class SmallWidgetReceiver : MolyWidgetReceiver()

class MediumWidgetReceiver : MolyWidgetReceiver()

abstract class MolyWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = MolyWidget()

    /** Also called after a restart, which clears alarms. */
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        WidgetStore(context).settleLooks(placedWidgets(context).map { it.first })
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        redrawInTime(context)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        WidgetStore(context).forgetLooks(appWidgetIds)
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        RefreshWorker.schedule(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        RefreshWorker.schedule(context) // stops when this was the last widget
    }
}

/** Every Moly widget on the home screen: its id, and whether it is a wide one. */
fun placedWidgets(context: Context): List<Pair<Int, Boolean>> {
    val manager = AppWidgetManager.getInstance(context)
    return listOf(SmallWidgetReceiver::class.java to false, MediumWidgetReceiver::class.java to true)
        .flatMap { (receiver, wide) -> manager.getAppWidgetIds(ComponentName(context, receiver)).map { it to wide } }
}

/** A running Glance session only recomposes, so stored data is read again whenever this changes. */
private val redraws = MutableStateFlow(0)

suspend fun redrawWidgets(context: Context) {
    redraws.value++
    MolyWidget().updateAll(context)
    redrawInTime(context)
}

/**
 * Takes an ended moment or gesture off the home screen, offers the button again, counts a new day together and changes
 * scheduled colours, also without a connection. An alarm
 * rather than WorkManager, because Android holds back a single waiting job for up to half an hour. It doesn't wake
 * the phone: nobody looks at a widget while the screen is off, and the alarm is delivered when the phone wakes up.
 */
private fun redrawInTime(context: Context) {
    val alarms = context.getSystemService(AlarmManager::class.java)
    fun redraw(code: Int, at: Instant?, action: String? = null, window: Duration = Duration.ofMinutes(10)) {
        val redraw = PendingIntent.getBroadcast(
            context, code, Intent(context, WidgetEvents::class.java).setAction(action), PendingIntent.FLAG_IMMUTABLE,
        )
        // Without the exact-alarm permission Android wants a window. Ten minutes are enough for all alarms, and for one that
        // is due soon three quarters of the time until then.
        if (at == null) alarms.cancel(redraw) else alarms.setWindow(AlarmManager.RTC, at.plusSeconds(1).toEpochMilli(), window.toMillis(), redraw)
    }
    val store = WidgetStore(context)
    val snapshot = store.snapshot()
    val now = Instant.now()
    val status = snapshot?.statusAt(now)
    val gesture = snapshot?.gestureAt(now)
    val tomorrow = LocalDate.now().plusDays(1).atStartOfDay(ZoneId.systemDefault()).toInstant() // a new day together
    redraw(
        0,
        listOfNotNull(
            status?.expiresAt, gesture?.expiresAt, store.sent?.end?.takeIf { it > now }, tomorrow.takeIf { snapshot?.togetherSince != null },
            store.display.nextChange(ZonedDateTime.now()),
        ).minOrNull(),
    )
    // "now" becomes "1m ago". Has its own alarm, so that waiting for it never holds back an end.
    redraw(2, (gesture ?: status)?.createdAt?.plus(A_MINUTE)?.takeIf { it > now })
    // Asks the server again. While the phone sleeps this waits, costs nothing, and comes as soon as somebody picks it up.
    val again = if (store.hearsNews(now)) WidgetEvents.NET else WidgetEvents.AGAIN
    redraw(
        3, now.plus(again).takeIf { store.signedIn && placedWidgets(context).isNotEmpty() }, WidgetEvents.REFRESH,
        window = again.multipliedBy(3).dividedBy(4),
    )
}

/** Something ended, it is time to ask for news, the app was updated, or the home screen placed a widget that the app had offered. */
class WidgetEvents : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val store = WidgetStore(context)
        val placed = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        if (intent.action == PLACED && placed != AppWidgetManager.INVALID_APPWIDGET_ID) {
            store.setLook(placed, WidgetLook.of { intent.extras?.get(it) })
        }
        store.settleLooks(placedWidgets(context).map { it.first })
        val refresh = intent.action == REFRESH
        if (refresh) redrawInTime(context) // the next one first, whatever becomes of this one
        val pending = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                if (!refresh || RefreshWorker.fetchNews(context).changed) redrawWidgets(context)
            } finally {
                pending.finish()
            }
        }
    }

    companion object {
        private const val PLACED = "app.moly.moly.WIDGET_PLACED"
        const val REFRESH = "app.moly.moly.REFRESH"

        /** How soon the server is asked again. Android adds up to three quarters of it. */
        val AGAIN: Duration = Duration.ofMinutes(1)

        /** The same for a phone that is told when there is news. It only asks in case something got lost. */
        val NET: Duration = Duration.ofMinutes(15)

        /** Reports back which widget the home screen made, so it gets the look that was chosen for it. */
        fun placed(context: Context, look: WidgetLook): PendingIntent {
            val intent = Intent(context, WidgetEvents::class.java).setAction(PLACED)
                .putExtra("design", look.design).putExtra("color", look.color)
                .putExtra("showName", look.showName).putExtra("showDays", look.showDays).putExtra("calm", look.calm)
            // The home screen has to add the new id. Nobody else can: the intent names this class.
            val mutable = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
            return PendingIntent.getBroadcast(context, 1, intent, PendingIntent.FLAG_UPDATE_CURRENT or mutable)
        }
    }
}

/** The partner on the home screen. It never claims to be live: there is always an age next to a moment. */
class MolyWidget(private val preview: WidgetLook? = null) : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val open = Intent(Intent.ACTION_VIEW, Uri.parse("moly://app/home/partner"), context, MainActivity::class.java)
        provideContent {
            val redraw by redraws.collectAsState()
            val content = remember(redraw) {
                WidgetContent.load(context, preview ?: WidgetStore(context).look(GlanceAppWidgetManager(context).getAppWidgetId(id)))
            }
            WidgetCard(content, LocalSize.current, open)
        }
    }
}
