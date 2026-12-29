package app.moly.moly.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.text.format.DateUtils
import androidx.annotation.StringRes
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.updateAll
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.padding
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextAlign
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import app.moly.moly.MainActivity
import app.moly.moly.R
import java.io.File
import java.time.Instant
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch

class SmallWidgetReceiver : MolyWidgetReceiver()

class MediumWidgetReceiver : MolyWidgetReceiver()

abstract class MolyWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = MolyWidget()

    /** Also called after a restart, which clears alarms. */
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        redrawAtExpiry(context)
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

/** A running Glance session only recomposes, so stored data is read again whenever this changes. */
private val redraws = MutableStateFlow(0)

suspend fun redrawWidgets(context: Context) {
    redraws.value++
    MolyWidget().updateAll(context)
    redrawAtExpiry(context)
}

/**
 * Takes an ended moment off the home screen, also without a connection. An alarm rather than WorkManager, because
 * Android holds back a single waiting job for up to half an hour. It doesn't wake the phone: nobody looks at a
 * widget while the screen is off, and the alarm is delivered when the phone wakes up.
 */
private fun redrawAtExpiry(context: Context) {
    val alarms = context.getSystemService(AlarmManager::class.java)
    val redraw = PendingIntent.getBroadcast(
        context, 0, Intent(context, ExpiryReceiver::class.java), PendingIntent.FLAG_IMMUTABLE,
    )
    val snapshot = WidgetStore(context).snapshot()
    val status = snapshot?.statusAt(Instant.now()) ?: return alarms.cancel(redraw)
    val end = status.expiresAt.minus(snapshot.serverAhead).plusSeconds(1).toEpochMilli()
    // Ten minutes is the shortest window Android accepts without the exact-alarm permission.
    alarms.setWindow(AlarmManager.RTC, end, 10 * 60_000L, redraw)
}

class ExpiryReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pending = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                redrawWidgets(context)
            } finally {
                pending.finish()
            }
        }
    }
}

/** The partner's postcard on the home screen. It never claims to be live: there is always a time next to it. */
class MolyWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Responsive(setOf(SMALL, MEDIUM))

    override suspend fun provideGlance(context: Context, id: GlanceId) = provideContent {
        val redraw by redraws.collectAsState()
        val card = remember(redraw) { Card.load(context) }
        val open = Intent(Intent.ACTION_VIEW, Uri.parse("moly://app/home/partner"), context, MainActivity::class.java)
        val frame = GlanceModifier.fillMaxSize().appWidgetBackground().background(MolyTokens.postcard)
            .cornerRadius(MolyTokens.radiusPanel).padding(MolyTokens.spaceSm).clickable(actionStartActivity(open))
            .semantics { contentDescription = card.spoken }
        if (LocalSize.current.width >= MEDIUM.width) Medium(card, frame) else Small(card, frame)
    }

    private companion object {
        val SMALL = DpSize(110.dp, 110.dp)
        val MEDIUM = DpSize(250.dp, 110.dp)
    }
}

@Composable
private fun Small(card: Card, frame: GlanceModifier) = Column(frame, horizontalAlignment = Alignment.CenterHorizontally) {
    Picture(card, GlanceModifier.defaultWeight().fillMaxWidth())
    Line(card.what, bold = true, TextAlign.Center)
    if (card.time.isNotEmpty()) Line(card.time, bold = false, TextAlign.Center)
}

@Composable
private fun Medium(card: Card, frame: GlanceModifier) = Row(frame, verticalAlignment = Alignment.CenterVertically) {
    Column(GlanceModifier.defaultWeight().padding(start = MolyTokens.spaceSm)) {
        if (card.name.isNotEmpty()) {
            Text(
                "${card.name} ♡",
                maxLines = 1,
                style = TextStyle(ColorProvider(MolyTokens.primary), MolyTokens.signatureSize, FontWeight.Bold),
            )
        }
        Text(
            card.what,
            maxLines = 2,
            style = TextStyle(ColorProvider(MolyTokens.onPostcard), MolyTokens.bodySize, FontWeight.Bold),
        )
        if (card.time.isNotEmpty()) Line(card.time, bold = false, TextAlign.Start)
    }
    Picture(card, GlanceModifier.defaultWeight().fillMaxHeight())
}

@Composable
private fun Picture(card: Card, modifier: GlanceModifier) = Image(
    provider = card.art?.let(::ImageProvider) ?: ImageProvider(R.drawable.widget_neutral),
    contentDescription = null,
    modifier = modifier,
    contentScale = ContentScale.Fit,
)

@Composable
private fun Line(text: String, bold: Boolean, align: TextAlign) = Text(
    text,
    maxLines = 2, // the time must stay readable with large text
    style = TextStyle(
        ColorProvider(MolyTokens.onPostcard),
        MolyTokens.metadataSize,
        if (bold) FontWeight.Bold else FontWeight.Normal,
        textAlign = align,
    ),
)

/** Ready-to-draw content. */
private class Card(val name: String, val what: String, val time: String, val art: Bitmap?, val spoken: String) {
    companion object {
        /** Unknown kinds come from a newer app and are shown neutrally. */
        private val kinds = mapOf(
            "AWAKE" to R.string.status_awake,
            "SLEEPING" to R.string.status_sleeping,
            "BUSY" to R.string.status_busy,
            "MISSING_YOU" to R.string.status_missing_you,
            "FREE_FOR_CALL" to R.string.status_free_for_call,
        )

        fun load(context: Context): Card {
            val store = WidgetStore(context)
            val snapshot = store.snapshot()
            if (store.hidden || snapshot == null) {
                val text = context.getString(if (store.hidden) R.string.widget_hidden else R.string.widget_open)
                return Card("", text, "", null, text)
            }
            val status = snapshot.statusAt(Instant.now())
            val what = context.getString(status?.let { kinds[it.kind] ?: R.string.status_unknown } ?: R.string.status_none)
            val time = when {
                status == null -> context.time(R.string.updated_at, snapshot.savedAt)
                status.kind == "FREE_FOR_CALL" -> context.time(R.string.free_until, status.expiresAt)
                else -> context.time(R.string.shared_at, status.createdAt)
            }
            val pose = status?.kind?.takeIf(kinds::containsKey)?.lowercase() ?: "neutral"
            return Card(
                snapshot.name, what, time, picture(store.artDirectory, snapshot.lookKey, pose),
                context.getString(R.string.spoken, snapshot.name, what, time),
            )
        }

        /** Until the app has drawn a changed look, the previous one is still the right person. */
        private fun picture(art: File, lookKey: String, pose: String): Bitmap? {
            val folder = File(art, lookKey).takeIf(File::isDirectory)
                ?: art.listFiles { f -> f.isDirectory && !f.name.startsWith(".") }?.firstOrNull()
                ?: return null
            return BitmapFactory.decodeFile(File(folder, "$pose.png").path)
        }

        /** `10:42 AM` today, with the weekday otherwise, in this phone's time zone and clock style. */
        private fun Context.time(@StringRes text: Int, at: Instant): String {
            val millis = at.toEpochMilli()
            val day = if (DateUtils.isToday(millis)) 0 else DateUtils.FORMAT_SHOW_WEEKDAY or DateUtils.FORMAT_ABBREV_WEEKDAY
            return getString(text, DateUtils.formatDateTime(this, millis, DateUtils.FORMAT_SHOW_TIME or day))
        }
    }
}
