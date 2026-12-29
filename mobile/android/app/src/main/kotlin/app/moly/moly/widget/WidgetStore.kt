package app.moly.moly.widget

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.core.content.edit
import java.io.File
import java.security.KeyStore
import java.time.Duration
import java.time.Instant
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import org.json.JSONObject

/** What the partner shared, reduced to what a home screen may show. */
data class Snapshot(
    val pairId: String,
    val revision: Long,
    val name: String,
    /** Names the folder with this look's pictures. Same rule as Look.key in Dart. */
    val lookKey: String,
    val status: Status?,
    val savedAt: Instant,
    /** How far the server's clock is ahead of this phone's. */
    val serverAhead: Duration,
) {
    data class Status(val kind: String, val createdAt: Instant, val expiresAt: Instant)

    /** The status, unless it has run out in the meantime. */
    fun statusAt(now: Instant): Status? = status?.takeIf { it.expiresAt.isAfter(now.plus(serverAhead)) }
}

/**
 * Everything the widget needs without Flutter: the display snapshot, finished pictures and a token that can only
 * read this snapshot. Private to the app and excluded from backups.
 */
class WidgetStore(private val context: Context) {
    private val prefs = context.getSharedPreferences("moly_widget", Context.MODE_PRIVATE)

    val artDirectory: File get() = File(context.filesDir, "widget-art").apply { mkdirs() }

    /** Rises whenever the pair or account is forgotten. A download that started before may no longer write. */
    val epoch: Int get() = prefs.getInt("epoch", 0)

    var hidden: Boolean
        get() = prefs.getBoolean("hidden", false)
        set(value) = prefs.edit(commit = true) { putBoolean("hidden", value) }

    val display: Display
        get() = prefs.getString("display", null)?.let { runCatching { Display.parse(it) }.getOrNull() } ?: Display.DEFAULT

    fun setDisplay(json: String) {
        Display.parse(json) // refuses what it couldn't read later
        prefs.edit(commit = true) { putString("display", json) }
    }

    fun look(widget: Int): WidgetLook =
        prefs.getString("look_$widget", null)?.let { json -> JSONObject(json).let { WidgetLook.of(it::opt) } } ?: WidgetLook.DEFAULT

    fun setLook(widget: Int, look: WidgetLook) =
        prefs.edit(commit = true) { putString("look_$widget", JSONObject(look.toMap()).toString()) }

    fun forgetLooks(widgets: IntArray) = prefs.edit { widgets.forEach { remove("look_$it") } }

    /**
     * Gives every placed widget a look of its own, once. Widgets from before there was a choice keep looking like a
     * postcard. All later ones start with the default.
     */
    fun settleLooks(placed: List<Int>): Unit = synchronized(lock) {
        val app = context.packageManager.getPackageInfo(context.packageName, 0)
        val old = !prefs.contains("looks") && app.firstInstallTime != app.lastUpdateTime
        for (widget in placed) {
            if (!prefs.contains("look_$widget")) setLook(widget, if (old) WidgetLook.BEFORE else WidgetLook.DEFAULT)
        }
        prefs.edit(commit = true) { putInt("looks", 1) }
    }

    fun snapshot(): Snapshot? = prefs.getString("snapshot", null)?.let {
        parse(it, Instant.ofEpochMilli(prefs.getLong("savedAt", 0)))
    }

    /** Ignores answers for a forgotten pair and revisions older than the one shown. */
    fun save(json: String, startedIn: Int): Unit = synchronized(lock) {
        val now = Instant.now()
        val new = parse(json, now)
        val old = snapshot()
        if (startedIn != epoch || (old != null && old.pairId == new.pairId && old.revision > new.revision)) return
        prefs.edit(commit = true) {
            putString("snapshot", json)
            putLong("savedAt", now.toEpochMilli())
        }
    }

    fun clear(forgetToken: Boolean): Unit = synchronized(lock) {
        prefs.edit(commit = true) {
            putInt("epoch", epoch + 1)
            remove("snapshot")
            remove("savedAt")
            remove("display") // another account may have another plan
            if (forgetToken) {
                remove("token")
                remove("baseUrl")
            }
        }
        artDirectory.deleteRecursively()
    }

    data class Access(val baseUrl: String, val token: String)

    fun saveAccess(baseUrl: String, token: String) = prefs.edit(commit = true) {
        putString("baseUrl", baseUrl)
        putString("token", seal(token))
    }

    fun access(): Access? {
        val baseUrl = prefs.getString("baseUrl", null) ?: return null
        val token = prefs.getString("token", null)?.let { runCatching { open(it) }.getOrNull() } ?: return null
        return Access(baseUrl, token)
    }

    private fun parse(json: String, savedAt: Instant): Snapshot {
        val root = JSONObject(json)
        val partner = root.getJSONObject("partner")
        val look = partner.getJSONObject("look")
        val status = partner.optJSONObject("status")
        return Snapshot(
            pairId = root.getString("pairId"),
            revision = root.getLong("revision"),
            name = partner.getString("nickname"),
            lookKey = look.keys().asSequence().sorted().joinToString("-") { look.getString(it).filter(Char::isLetterOrDigit) },
            status = status?.let {
                Snapshot.Status(it.getString("kind"), Instant.parse(it.getString("createdAt")), Instant.parse(it.getString("expiresAt")))
            },
            savedAt = savedAt,
            serverAhead = Duration.between(savedAt, Instant.parse(root.getString("serverTime"))),
        )
    }

    // The key never leaves the Android Keystore.
    private fun key(): SecretKey {
        val keystore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (keystore.getKey(KEY, null) as SecretKey?)?.let { return it }
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").apply {
            init(
                KeyGenParameterSpec.Builder(KEY, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .build(),
            )
        }.generateKey()
    }

    private fun seal(text: String): String {
        val cipher = Cipher.getInstance(AES).apply { init(Cipher.ENCRYPT_MODE, key()) }
        return Base64.encodeToString(cipher.iv + cipher.doFinal(text.toByteArray()), Base64.NO_WRAP)
    }

    private fun open(sealed: String): String {
        val bytes = Base64.decode(sealed, Base64.NO_WRAP)
        val cipher = Cipher.getInstance(AES).apply { init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, bytes, 0, 12)) }
        return String(cipher.doFinal(bytes, 12, bytes.size - 12))
    }

    private companion object {
        const val KEY = "moly_widget"
        const val AES = "AES/GCM/NoPadding"
        val lock = Any()
    }
}
