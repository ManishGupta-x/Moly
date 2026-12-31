package app.moly.moly.widget

import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.text.format.DateUtils
import app.moly.moly.R
import java.io.File
import java.time.Instant
import java.time.LocalDate
import java.time.LocalTime

/** What one widget shows right now, ready to be painted. */
class WidgetContent(
    /** Null while the widget is closed: hidden, or nobody is there yet. */
    val design: Design?,
    /** Recolours the painting. Null keeps its own colours. */
    val tint: Palette?,
    /** For everything on a plain background. */
    val palette: Palette,
    val plain: Boolean,
    /** Without any decoration. */
    val calm: Boolean,
    val figure: Bitmap?,
    val words: Words,
    /** What the button did last, for as long as it says so. */
    val sent: Sent?,
    val canSend: Boolean,
    val hidden: Boolean,
    val spoken: String,
) {
    class Words(
        val name: String?,
        val what: String,
        /** What the partner would say, and the drawing that belongs to the moment. */
        val says: String,
        val picture: String,
        /** What the partner chose instead of a drawing. */
        val emoji: String?,
        val until: String?,
        val sharedAt: Instant?,
        val sharedText: String?,
        /** `268d`, how long the two have been together. The first day has no number yet. */
        val days: String?,
        /** Nothing is shared, and nothing was sent. */
        val quiet: Boolean,
    )

    /** What a tap on the button sends. */
    val kind get() = sent?.kind ?: if (words.quiet) "HI" else "HUG"

    /** What stands on the button. */
    val label get() = when {
        sent?.arrived == false -> R.string.send_failed
        kind == "HI" -> if (sent == null) R.string.send_hi else R.string.hi_sent
        else -> if (sent == null) R.string.send_hug else R.string.hug_sent
    }

    companion object {
        /** What a moment is called, what the partner would say, and its drawing. */
        private class Moment(val what: Int, val says: Int, val picture: String)

        /** Unknown kinds come from a newer app and are shown neutrally. */
        private val kinds = mapOf(
            "AWAKE" to Moment(R.string.status_awake, R.string.say_awake, "moment_awake"),
            "SLEEPING" to Moment(R.string.status_sleeping, R.string.say_sleeping, "moment_sleeping"),
            "BUSY" to Moment(R.string.status_busy, R.string.status_busy, "moment_busy"),
            "MISSING_YOU" to Moment(R.string.status_missing_you, R.string.say_missing_you, "moment_missing"),
            "FREE_FOR_CALL" to Moment(R.string.status_free_for_call, R.string.say_free_for_call, "moment_call"),
            "IN_MEETING" to Moment(R.string.status_in_meeting, R.string.status_in_meeting, "moment_meeting"),
            "STUDYING" to Moment(R.string.status_studying, R.string.status_studying, "moment_studying"),
            "FOCUSING" to Moment(R.string.status_focusing, R.string.status_focusing, "moment_focusing"),
            "ON_MY_WAY" to Moment(R.string.status_on_my_way, R.string.say_on_my_way, "moment_onway"),
            "TRAVELLING" to Moment(R.string.status_travelling, R.string.say_travelling, "moment_travelling"),
            "TAKING_BREAK" to Moment(R.string.status_taking_break, R.string.status_taking_break, "moment_break"),
            "NEED_HUG" to Moment(R.string.status_need_hug, R.string.say_need_hug, "moment_needhug"),
            "THINKING_OF_YOU" to Moment(R.string.status_thinking_of_you, R.string.status_thinking_of_you, "moment_thinking"),
            "LOVE_YOU" to Moment(R.string.status_love_you, R.string.say_love_you, "moment_love"),
            "EATING" to Moment(R.string.status_eating, R.string.say_eating, "moment_eating"),
            "WORKING_OUT" to Moment(R.string.status_working_out, R.string.status_working_out, "moment_gym"),
            "WATCHING" to Moment(R.string.status_watching, R.string.status_watching, "moment_watching"),
            "GAMING" to Moment(R.string.status_gaming, R.string.status_gaming, "moment_gaming"),
            "UNWELL" to Moment(R.string.status_unwell, R.string.status_unwell, "moment_unwell"),
        )
        private val unknown = Moment(R.string.status_unknown, R.string.status_unknown, "icon_moly")
        private val none = Moment(R.string.status_none, R.string.say_none, "moment_none")

        /** The same for what the partner may send, and the pose that goes with it. */
        private val gestures = mapOf(
            "HUG" to (Moment(R.string.say_hug, R.string.say_hug, "moment_needhug") to "heart_hug"),
            "HI" to (Moment(R.string.say_hi, R.string.say_hi, "gesture_hi") to "awake"),
            "KISS" to (Moment(R.string.say_kiss, R.string.say_kiss, "icon_moly") to "heart_hug"),
            "MISS_YOU_TOO" to (Moment(R.string.say_miss_you_too, R.string.say_miss_you_too, "icon_moly") to "heart_hug"),
            "FREE_NOW" to (Moment(R.string.say_free_now, R.string.say_free_now, "moment_call") to "awake"),
            "BUSY_NOW" to (Moment(R.string.status_busy, R.string.status_busy, "moment_busy") to "busy"),
        )

        /** The partner plans around the end of these. Same as StatusKind.hasEnd in Dart. */
        private val withEnd = setOf(
            "BUSY", "IN_MEETING", "STUDYING", "FOCUSING", "FREE_FOR_CALL", "ON_MY_WAY", "TRAVELLING", "TAKING_BREAK", "EATING", "WORKING_OUT", "WATCHING", "GAMING", "OWN",
        )

        /** For moments without a pose of their own. Same as Pose.of in Dart. */
        private val poses = mapOf(
            "THINKING_OF_YOU" to "missing_you", "LOVE_YOU" to "heart_hug", "WORKING_OUT" to "on_my_way",
            "WATCHING" to "phone", "UNWELL" to "need_hug", "TRAVELLING" to "on_my_way",
        )

        /** Whether the partner chose an emoji. Otherwise a sign is the name of one of Moly's drawings. */
        fun isEmoji(sign: String?) = !sign.isNullOrEmpty() && sign.none { it in 'a'..'z' }

        /** The kind that a moment of one's own borrows drawing and pose from. */
        fun borrowed(sign: String?): String? = kinds.entries.firstOrNull { it.value.picture == "moment_$sign" }?.key

        fun load(phone: Context, look: WidgetLook): WidgetContent {
            val context = phone.inMolysLanguage()
            val store = WidgetStore(context)
            val snapshot = store.snapshot()
            val blush = MolyTokens.palettes.getValue("blush")
            if (store.hidden || snapshot == null) {
                val nobody = Words(null, "", "", none.picture, null, null, null, null, null, quiet = true)
                return WidgetContent(
                    null, null, blush, plain = true, calm = true, null, nobody, sent = null, canSend = false, store.hidden,
                    context.getString(if (store.hidden) R.string.app_name else R.string.widget_open),
                )
            }

            val now = Instant.now()
            val status = snapshot.statusAt(now)
            val gesture = snapshot.gestureAt(now)
            val news = maxOf(status?.createdAt ?: Instant.MIN, gesture?.createdAt ?: Instant.MIN)
            val display = store.display
            val level = display.levelAt(now)
            // When a plan ends the widget stays, with the closest free look.
            var design = MolyTokens.designs[look.design] ?: MolyTokens.designs.getValue(WidgetLook.DEFAULT.design)
            if (design.level > level) design = MolyTokens.designs.getValue(design.fallback)
            val night = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
            // ponytail: when the phone turns dark by itself, this follows with the next refresh. Android tells no widget.
            val tint = when (look.color) {
                "signature" -> null
                "app" -> MolyTokens.palettes[display.colorsAt(LocalTime.now()).palette(night)].takeIf { it == null || it.level <= level } ?: blush
                "moment" -> MolyTokens.palettes[MolyTokens.momentPalettes[status?.kind]] ?: blush
                else -> MolyTokens.palettes[look.color]?.takeIf { it.level <= level }
            }
            val plain = look.calm || design.flat
            val palette = tint ?: if (design.ink == androidx.compose.ui.graphics.Color.White) MolyTokens.palettes.getValue("midnight") else blush

            val own = status?.takeIf { gesture == null && it.kind == "OWN" && !it.title.isNullOrBlank() }
            // What it is, or what it looks like.
            val kind = if (own != null) borrowed(own.sign) else status?.kind
            val moment = gesture?.let { gestures.getValue(it.kind).first } ?: status?.let { kinds[kind] ?: unknown } ?: none
            val shared = (gesture ?: status)?.createdAt
            val together = snapshot.togetherSince?.takeIf { look.showDays }?.let { Together.since(it, LocalDate.now()) }
            val words = Words(
                snapshot.name.takeIf { look.showName }, own?.title ?: context.getString(moment.what), own?.title ?: context.getString(moment.says),
                moment.picture, own?.sign?.takeIf(::isEmoji),
                until = status?.takeIf { gesture == null && it.kind in withEnd }?.let { context.time(R.string.until, it.expiresAt) },
                shared, shared?.let { context.time(R.string.shared_at, it) },
                days = when {
                    together == null || together == Together(0, 0) -> null
                    together.years == 0 -> context.getString(R.string.days, together.days)
                    together.days == 0 -> context.getString(R.string.years, together.years)
                    else -> context.getString(R.string.years_days, together.years, together.days)
                },
                quiet = moment === none,
            )
            val pose = when {
                gesture != null -> gestures.getValue(gesture.kind).second
                status == null || design.resting == "heart_hug" && status.kind == "MISSING_YOU" -> design.resting
                kind in kinds -> poses[kind] ?: kind!!.lowercase()
                else -> "neutral"
            }
            val spoken = when { // how long together
                together == null -> null
                together == Together(0, 0) -> context.getString(R.string.together_today)
                together.years == 0 -> context.getString(R.string.together_days, together.days)
                together.days == 0 -> context.getString(R.string.together_years, together.years)
                else -> context.getString(R.string.together_years_days, together.years, together.days)
            }
            val sent = store.sent?.takeIf { it.end > now && it.at > news }
            // Once it was used, the button is only painted.
            val answered = sent?.takeIf { it.arrived }?.let { context.getString(if (it.kind == "HI") R.string.hi_sent else R.string.hug_sent) }
            return WidgetContent(
                design, tint, palette, plain, look.calm, picture(store.artDirectory, snapshot.lookKey, pose), words, sent,
                snapshot.canSend, hidden = false,
                listOfNotNull(words.name, words.what, words.until, words.sharedText, spoken, answered).joinToString(". "),
            )
        }

        /** Until the app has drawn a changed look, the previous one is still the right person. */
        private fun picture(art: File, lookKey: String, pose: String): Bitmap? {
            val folder = File(art, lookKey).takeIf(File::isDirectory)
                ?: art.listFiles { f -> f.isDirectory && !f.name.startsWith(".") }?.firstOrNull()
                ?: return null
            // An update can bring poses that the app hasn't drawn yet.
            val file = File(folder, "$pose.png").takeIf(File::exists) ?: File(folder, "neutral.png")
            return BitmapFactory.decodeFile(file.path)
        }

        /** `10:42 AM` today, with the weekday otherwise, in this phone's time zone and clock style. */
        private fun Context.time(text: Int, at: Instant): String {
            val millis = at.toEpochMilli()
            val day = if (DateUtils.isToday(millis)) 0 else DateUtils.FORMAT_SHOW_WEEKDAY or DateUtils.FORMAT_ABBREV_WEEKDAY
            return getString(text, DateUtils.formatDateTime(this, millis, DateUtils.FORMAT_SHOW_TIME or day))
        }
    }
}
