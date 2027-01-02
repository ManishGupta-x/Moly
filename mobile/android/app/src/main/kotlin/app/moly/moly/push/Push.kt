package app.moly.moly.push

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.GoogleApiAvailabilityLight
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.plugin.common.MethodChannel

/** Where Google can reach this phone, and the way from there to Dart. */
object Push {
    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null

    /** Google's id of this installation, as far as it is known. It may come late, or not at all without a connection. */
    @Volatile private var id: String? = null

    /** Moly is on the screen, and shows the news itself. */
    @Volatile var open = false

    fun use(channel: MethodChannel?) {
        this.channel = channel
    }

    /** Not in a build without google-services.json, and not on a phone without Google. */
    fun possible(context: Context) = FirebaseApp.getApps(context).isNotEmpty() &&
        GoogleApiAvailabilityLight.getInstance().isGooglePlayServicesAvailable(context) == ConnectionResult.SUCCESS

    /** For Dart, which passes them on to the server. Nobody waits for Google: Dart is told when there is something new. */
    fun addresses(context: Context): Map<String, Any>? {
        if (!possible(context)) return null
        val known = id
        if (known == null) FirebaseMessaging.getInstance().register().addOnFailureListener { Log.w("Moly", "Google gave no address", it) }
        return known?.let { mapOf("platform" to "ANDROID", "token" to it, "alerts" to Notices.wanted(context)) }
    }

    fun registered(id: String) {
        if (this.id == id) return
        this.id = id
        changed()
    }

    /** The same phone, but somebody has changed what it wants to hear. */
    fun changed() = tell("addresses")

    fun news() = tell("news")

    private fun tell(what: String) {
        main.post { channel?.invokeMethod(what, null) }
    }
}
