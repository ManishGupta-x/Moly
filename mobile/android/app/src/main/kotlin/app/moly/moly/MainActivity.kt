package app.moly.moly

import app.moly.moly.push.Notices
import app.moly.moly.push.Push
import app.moly.moly.widget.WidgetChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var widgetChannel: WidgetChannel? = null
    private var soundChannel: SoundChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        widgetChannel = WidgetChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        soundChannel = SoundChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onStart() {
        super.onStart()
        Push.open = true
        Notices.clear(this)
    }

    override fun onStop() {
        Push.open = false
        super.onStop()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        Notices.answered(requestCode)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        widgetChannel?.close()
        soundChannel?.close()
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
