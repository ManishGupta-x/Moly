package app.moly.moly.push

import android.Manifest.permission.POST_NOTIFICATIONS
import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager.PERMISSION_GRANTED
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.NotificationChannelCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import app.moly.moly.MainActivity
import app.moly.moly.R
import app.moly.moly.widget.WidgetStore
import app.moly.moly.widget.inMolysLanguage
import kotlinx.coroutines.CompletableDeferred

/** Notifications that can be seen. Nobody gets one without having said yes twice: in Moly, and to the phone. */
object Notices {
    private const val CHANNEL = "partner"

    /** One at a time: the newest takes the place of the one before, so they never pile up. */
    private const val ONLY = 1
    private const val ASKING = 7001
    private var answer: CompletableDeferred<Unit>? = null

    private fun enabled(context: Context): Boolean {
        val manager = NotificationManagerCompat.from(context)
        val channel = manager.getNotificationChannelCompat(CHANNEL) // null until the first one, and on old phones
        return manager.areNotificationsEnabled() && channel?.importance != NotificationManagerCompat.IMPORTANCE_NONE
    }

    /**
     * `yes`, `no`, or `ask` as long as nobody has decided in Moly, or the phone would still ask. Phones before Android 13 have
     * no question of their own, so there the one in Moly is all.
     */
    private fun allowed(activity: Activity): String = when {
        !WidgetStore(activity).noticesDecided -> if (Build.VERSION.SDK_INT < 33 && !enabled(activity)) "no" else "ask"
        enabled(activity) -> "yes"
        Build.VERSION.SDK_INT >= 33 && activity.shouldShowRequestPermissionRationale(POST_NOTIFICATIONS) -> "ask"
        else -> "no"
    }

    /** Whether the server may send some to this phone. */
    fun wanted(context: Context) = WidgetStore(context).notices && enabled(context)

    /** For Dart. Null where pushes can't arrive. */
    fun state(activity: Activity): Map<String, Any>? {
        if (!Push.possible(activity)) return null
        val store = WidgetStore(activity)
        return mapOf("allowed" to allowed(activity), "on" to store.notices, "detail" to store.noticeDetail)
    }

    suspend fun set(activity: Activity, on: Boolean, detail: Boolean): Map<String, Any>? {
        WidgetStore(activity).setNotices(on, detail)
        // The phone asks its own question at most twice. After that only its settings can change the answer.
        if (on && Build.VERSION.SDK_INT >= 33 && activity.checkSelfPermission(POST_NOTIFICATIONS) != PERMISSION_GRANTED) {
            val asked = CompletableDeferred<Unit>().also { answer = it }
            activity.requestPermissions(arrayOf(POST_NOTIFICATIONS), ASKING)
            asked.await()
        }
        return state(activity)
    }

    /** The phone's question was answered, or put away. */
    fun answered(code: Int) {
        if (code == ASKING) answer?.complete(Unit)
    }

    /** Where the phone keeps its answer. */
    fun openSettings(activity: Activity) {
        val place = if (Build.VERSION.SDK_INT >= 26) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", activity.packageName, null))
        }
        activity.startActivity(place)
    }

    /** Whoever opens Moly sees the news itself. */
    fun clear(context: Context) = NotificationManagerCompat.from(context).cancelAll()

    fun show(context: Context, notice: Notice) {
        if (!wanted(context)) return
        val manager = NotificationManagerCompat.from(context)
        manager.createNotificationChannel( // also gives it its name in another language
            NotificationChannelCompat.Builder(CHANNEL, NotificationManagerCompat.IMPORTANCE_HIGH)
                .setName(context.inMolysLanguage().getString(R.string.notices)).setVibrationEnabled(true).build(),
        )
        fun build(notice: Notice) = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_notice)
            .setColor(0xFFFF0A62.toInt())
            .setContentTitle(notice.title ?: context.getString(R.string.app_name))
            .setContentText(notice.body)
            .setLargeIcon(notice.picture)
            .setCategory(NotificationCompat.CATEGORY_MESSAGE)
            .setPriority(NotificationCompat.PRIORITY_HIGH) // for phones without channels
            .setDefaults(NotificationCompat.DEFAULT_ALL)
        // The same way in as from a widget.
        val open = Intent(Intent.ACTION_VIEW, Uri.parse("moly://app${notice.page}"), context, MainActivity::class.java)
        val shown = build(notice)
            .setContentIntent(PendingIntent.getActivity(context, ONLY, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
            .setAutoCancel(true)
            // A locked phone that keeps secrets says only that there is something.
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPublicVersion(build(Notice.plain(context)).build())
            .build()
        try {
            manager.notify(ONLY, shown)
        } catch (_: SecurityException) {
            // The permission was taken back a moment ago.
        }
    }
}
