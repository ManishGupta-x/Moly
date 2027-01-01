package app.moly.moly

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

/** Moly's own short sounds. See lib/core/platform/sounds.dart. They mix with music, and a silent phone stays silent. */
class SoundChannel(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "moly/sound").also { it.setMethodCallHandler(this) }
    private val loaded = mutableMapOf<String, Int>()
    private val ready = mutableSetOf<Int>()

    /** Asked for before it was there. It is heard as soon as it is. */
    private var wanted: Int? = null
    private val pool = SoundPool.Builder()
        .setMaxStreams(2)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()
        .apply {
            setOnLoadCompleteListener { _, sound, status ->
                if (status != 0) return@setOnLoadCompleteListener
                ready += sound
                if (sound == wanted) play(sound)
            }
        }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val name = call.argument<String>("name")
        if (call.method !in setOf("load", "play") || name == null) return result.notImplemented()
        if (name !in loaded) load(name)
        if (call.method == "play" && audible()) loaded[name]?.let { if (it in ready) play(it) else wanted = it }
        result.success(null)
    }

    private fun audible() =
        context.getSystemService(AudioManager::class.java).ringerMode == AudioManager.RINGER_MODE_NORMAL

    private fun play(sound: Int) {
        wanted = null
        pool.play(sound, 1f, 1f, 1, 0, 1f)
    }

    private fun load(name: String) {
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset("assets/sounds/$name.wav")
        try {
            context.assets.openFd(key).use { loaded[name] = pool.load(it, 1) }
        } catch (_: IOException) {
            // There is no such sound.
        }
    }

    fun close() {
        channel.setMethodCallHandler(null)
        pool.release()
    }
}
