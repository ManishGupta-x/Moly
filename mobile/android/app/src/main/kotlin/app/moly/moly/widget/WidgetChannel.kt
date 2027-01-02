package app.moly.moly.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.glance.appwidget.compose
import app.moly.moly.push.Notices
import app.moly.moly.push.Push
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** The Flutter side of the widget. See lib/core/platform/widget_bridge.dart. */
class WidgetChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val context: Context = activity.applicationContext
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val channel = MethodChannel(messenger, "moly/widget")
    private val store = WidgetStore(context)

    init {
        Push.use(channel)
        channel.setMethodCallHandler { call, result ->
            scope.launch {
                try {
                    val answer: Any? = when (call.method) {
                        "show" -> {
                            store.save(call.argument<String>("snapshot")!!, store.epoch)
                            redrawWidgets(context)
                            RefreshWorker.soon(context)
                        }
                        "saveToken" -> {
                            store.saveAccess(call.argument<String>("baseUrl")!!, call.argument<String>("token")!!)
                            RefreshWorker.schedule(context)
                            RefreshWorker.soon(context)
                        }
                        "clear" -> {
                            store.clear(forgetToken = true)
                            redrawWidgets(context)
                        }
                        "putAway" -> {
                            store.putAway(call.argument<String>("gesture")!!)
                            redrawWidgets(context)
                        }
                        "isHidden" -> store.hidden
                        "setHidden" -> {
                            store.hidden = call.argument<Boolean>("hidden")!!
                            redrawWidgets(context)
                        }
                        "artDirectory" -> store.artDirectory.path
                        "timeZone" -> TimeZone.getDefault().id
                        "addresses" -> Push.addresses(context)
                        "notices" -> Notices.state(activity)
                        "setNotices" -> Notices.set(activity, call.argument<Boolean>("on")!!, call.argument<Boolean>("detail")!!).also { Push.changed() }
                        "openNoticeSettings" -> Notices.openSettings(activity)
                        "openPage" -> openPage(call.argument<String>("address")!!)
                        "openedByNotice" -> null // a notification leads to its page like a widget does, by its address
                        "place" -> place(call.argument<String>("size") == "medium", WidgetLook.of { call.argument<Any>(it) })
                        "placed" -> placedWidgets(context).map { (id, wide) ->
                            store.look(id).toMap() + mapOf("id" to id, "size" to if (wide) "medium" else "small")
                        }
                        "setLook" -> {
                            store.setLook(call.argument<Int>("id")!!, WidgetLook.of { call.argument<Any>(it) })
                            redrawWidgets(context)
                        }
                        "setDisplay" -> {
                            store.setDisplay(call.argument<String>("display")!!)
                            redrawWidgets(context)
                        }
                        else -> return@launch result.notImplemented()
                    }
                    result.success(answer.takeIf { it !is Unit })
                } catch (e: Exception) {
                    result.error("WIDGET", e.javaClass.simpleName, null)
                }
            }
        }
    }

    private fun openPage(address: String) {
        val page = Uri.parse(address)
        if (page.scheme == "https") activity.startActivity(Intent(Intent.ACTION_VIEW, page))
    }

    fun close() {
        Push.use(null)
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    /** True only means that the home screen is asking. [WidgetEvents] hears about it when it was placed. */
    private suspend fun place(medium: Boolean, look: WidgetLook): Boolean {
        val manager = AppWidgetManager.getInstance(context)
        if (!manager.isRequestPinAppWidgetSupported) return false
        val receiver = if (medium) MediumWidgetReceiver::class.java else SmallWidgetReceiver::class.java
        // The phone's own dialog shows the widget as it was chosen.
        val picture = MolyWidget(look).compose(context, size = if (medium) DpSize(344.dp, 172.dp) else DpSize(164.dp, 164.dp))
        val extras = Bundle().apply { putParcelable(AppWidgetManager.EXTRA_APPWIDGET_PREVIEW, picture) }
        return manager.requestPinAppWidget(ComponentName(context, receiver), extras, WidgetEvents.placed(context, look))
    }
}
