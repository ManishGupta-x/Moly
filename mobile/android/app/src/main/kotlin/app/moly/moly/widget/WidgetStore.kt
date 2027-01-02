package app.moly.moly.widget

import android.content.res.Configuration
import java.util.Locale
import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.core.content.edit
import java.io.File
import java.security.KeyStore
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.MonthDay
import java.time.temporal.ChronoUnit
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
    /** The day the two count from. Null while neither has entered one. */
    val togetherSince: LocalDate?,
    /** A small gesture from the partner, like a hug. */
    val reaction: Status?,
    /**
     * Whether the button works right now. Only the server's own answer to the widget says so: not one that doesn't know
     * buttons on widgets yet, and not while this person has paused sharing.
     */
    val canSend: Boolean,
) {
    /** [title] and [sign], a drawing's name or an emoji, only come with a moment that the partner named themself. */
    data class Status(val kind: String, val createdAt: Instant, val expiresAt: Instant, val title: String? = null, val sign: String? = null)

    /** On this phone's clock, whatever the server's says. */
    private fun Status.here() = copy(createdAt = minOf(createdAt.minus(serverAhead), savedAt), expiresAt = expiresAt.minus(serverAhead))

    /** The status with the times of this phone, unless it has run out in the meantime. */
    fun statusAt(now: Instant): Status? = status?.here()?.takeIf { it.expiresAt > now }

    /**
     * What the partner sent after that. It is shown for an hour, then the widget says again what they are up to. Moly itself
     * keeps a gesture for longer.
     */
    fun gestureAt(now: Instant): Status? = reaction?.here()
        ?.let { it.copy(expiresAt = minOf(it.expiresAt, it.createdAt.plus(GESTURE_LASTS))) }
        ?.takeIf { it.expiresAt > now && it.createdAt > (statusAt(now)?.createdAt ?: Instant.MIN) && it.kind in GESTURES }

    companion object {
        private val GESTURE_LASTS = Duration.ofHours(1)
        val GESTURES = setOf("HUG", "HI", "KISS", "MISS_YOU_TOO", "FREE_NOW", "BUSY_NOW")
    }
}

/** The last gesture that was sent from a widget of this phone, or that didn't get through. */
data class Sent(val kind: String, val at: Instant, val arrived: Boolean) {
    /** How long the button says so before it offers the next one. */
    val end: Instant get() = at.plus(if (arrived) Duration.ofMinutes(10) else Duration.ofMinutes(1))
}

/**
 * How long the two have been together: full years, and the days since their last anniversary. Who began on a 29 February has
 * it on 1 March in the years between. Same as Together in Dart and Swift.
 */
data class Together(val years: Int, val days: Int) {
    companion object {
        fun since(from: LocalDate, today: LocalDate): Together {
            if (today <= from) return Together(0, 0) // where the partner is it may already be tomorrow
            val years = today.year - from.year - if (MonthDay.from(today) >= MonthDay.from(from)) 0 else 1
            val last = LocalDate.of(from.year + years, from.month, 1).plusDays(from.dayOfMonth - 1L)
            return Together(years, ChronoUnit.DAYS.between(last, today).toInt())
        }
    }
}

/**
 * Everything the widget needs without Flutter: the display snapshot, finished pictures and a token that can only
 * read this snapshot, and send a hug or say hi. Private to the app and excluded from backups.
 */
class WidgetStore(private val context: Context) {
    private val prefs = context.getSharedPreferences("moly_widget", Context.MODE_PRIVATE)

    val artDirectory: File get() = File(context.filesDir, "widget-art").apply { mkdirs() }

    /** Rises whenever the pair or account is forgotten. A download that started before may no longer write. */
    val epoch: Int get() = prefs.getInt("epoch", 0)

    var hidden: Boolean
        get() = prefs.getBoolean("hidden", false)
        set(value) = prefs.edit(commit = true) { putBoolean("hidden", value) }

    /** Notifications, as chosen in Moly. They belong to the phone, so they outlive an account. */
    val notices: Boolean get() = prefs.getBoolean("notices", false)

    /** They say what it is, and who sent it. */
    val noticeDetail: Boolean get() = prefs.getBoolean("noticeDetail", false)

    /** Whether anybody has chosen yet. */
    val noticesDecided: Boolean get() = prefs.contains("notices")

    fun setNotices(on: Boolean, detail: Boolean) = prefs.edit(commit = true) {
        putBoolean("notices", on)
        putBoolean("noticeDetail", detail)
    }

    fun heardNews() = prefs.edit { putLong("heardAt", Instant.now().toEpochMilli()) }

    /** Pushes reach this phone. After a day without any it asks by itself again, should they have stopped for some reason. */
    fun hearsNews(now: Instant): Boolean = now < Instant.ofEpochMilli(prefs.getLong("heardAt", 0)).plus(Duration.ofDays(1))

    /** The partner's gesture that was put away in Moly. The server still sends it until it runs out. */
    fun putAway(gesture: String) = prefs.edit(commit = true) { putString("putAway", gesture) }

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

    /** What the button on a widget did last. */
    val sent: Sent?
        get() = prefs.getString("sent", null)?.let(::JSONObject)?.let {
            Sent(it.getString("kind"), Instant.ofEpochMilli(it.getLong("at")), it.getBoolean("arrived"))
        }

    fun save(sent: Sent, startedIn: Int): Unit = synchronized(lock) {
        if (startedIn != epoch) return
        val json = JSONObject(mapOf("kind" to sent.kind, "at" to sent.at.toEpochMilli(), "arrived" to sent.arrived))
        prefs.edit(commit = true) { putString("sent", json.toString()) }
    }

    fun clear(forgetToken: Boolean): Unit = synchronized(lock) {
        prefs.edit(commit = true) {
            putInt("epoch", epoch + 1)
            remove("snapshot")
            remove("savedAt")
            remove("sent")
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

    /** Whether there is somebody to ask about. */
    val signedIn: Boolean get() = prefs.contains("token")

    fun access(): Access? {
        val baseUrl = prefs.getString("baseUrl", null) ?: return null
        val token = prefs.getString("token", null)?.let { runCatching { open(it) }.getOrNull() } ?: return null
        return Access(baseUrl, token)
    }

    private fun parse(json: String, savedAt: Instant): Snapshot {
        val root = JSONObject(json)
        val partner = root.getJSONObject("partner")
        val look = partner.getJSONObject("look")
        fun status(json: JSONObject?) = json?.let {
            fun text(name: String) = if (it.isNull(name)) null else it.getString(name)
            Snapshot.Status(
                it.getString("kind"), Instant.parse(it.getString("createdAt")), Instant.parse(it.getString("expiresAt")), text("title"), text("sign"),
            )
        }
        return Snapshot(
            pairId = root.getString("pairId"),
            revision = root.getLong("revision"),
            name = partner.getString("nickname"),
            lookKey = look.keys().asSequence().sorted().joinToString("-") { look.getString(it).filter(Char::isLetterOrDigit) },
            status = status(partner.optJSONObject("status")),
            savedAt = savedAt,
            serverAhead = Duration.between(savedAt, Instant.parse(root.getString("serverTime"))),
            togetherSince = if (root.isNull("togetherSince")) null else LocalDate.parse(root.getString("togetherSince")),
            reaction = status(root.optJSONObject("reaction")?.takeIf { !it.has("id") || it.getString("id") != prefs.getString("putAway", null) }),
            canSend = root.optBoolean("canSend"),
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

/** The same phone, with the words of the language that was chosen in Moly. */
internal fun Context.inMolysLanguage(): Context {
    val language = WidgetStore(this).display.language ?: return this
    val here = Configuration(resources.configuration).apply { setLocale(Locale.forLanguageTag(language)) }
    return createConfigurationContext(here)
}
