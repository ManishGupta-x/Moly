package app.moly.moly.widget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** The Flutter side of the widget. See lib/core/platform/widget_bridge.dart. */
class WidgetChannel(private val context: Context, messenger: BinaryMessenger) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val channel = MethodChannel(messenger, "moly/widget")
    private val store = WidgetStore(context)

    init {
        channel.setMethodCallHandler { call, result ->
            scope.launch {
                try {
                    val answer: Any? = when (call.method) {
                        "show" -> {
                            store.save(call.argument<String>("snapshot")!!, store.epoch)
                            redrawWidgets(context)
                        }
                        "saveToken" -> {
                            store.saveAccess(call.argument<String>("baseUrl")!!, call.argument<String>("token")!!)
                            RefreshWorker.schedule(context)
                        }
                        "clear" -> {
                            store.clear(forgetToken = true)
                            redrawWidgets(context)
                        }
                        "isHidden" -> store.hidden
                        "setHidden" -> {
                            store.hidden = call.argument<Boolean>("hidden")!!
                            redrawWidgets(context)
                        }
                        "artDirectory" -> store.artDirectory.path
                        "place" -> place(call.argument<String>("size") == "medium")
                        else -> return@launch result.notImplemented()
                    }
                    result.success(answer.takeIf { it !is Unit })
                } catch (e: Exception) {
                    result.error("WIDGET", e.javaClass.simpleName, null)
                }
            }
        }
    }

    fun close() {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    private fun place(medium: Boolean): Boolean {
        val manager = AppWidgetManager.getInstance(context)
        if (!manager.isRequestPinAppWidgetSupported) return false
        val receiver = if (medium) MediumWidgetReceiver::class.java else SmallWidgetReceiver::class.java
        return manager.requestPinAppWidget(ComponentName(context, receiver), null, null)
    }
}
