package app.moly.moly

import app.moly.moly.widget.WidgetChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var widgetChannel: WidgetChannel? = null
    private var soundChannel: SoundChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        widgetChannel = WidgetChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        soundChannel = SoundChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        widgetChannel?.close()
        soundChannel?.close()
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
