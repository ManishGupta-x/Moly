package app.moly.moly.widget

import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.text.format.DateUtils
import app.moly.moly.R
import java.io.File
import java.time.Instant
import java.time.LocalTime

/** What one widget shows right now, ready to be laid out. */
class WidgetContent(
    val design: Design,
    /** Recolours the painting. Null keeps its own colours. */
    val tint: Palette?,
    /** For everything on a plain background. */
    val palette: Palette,
    val plain: Boolean,
    val figure: Bitmap?,
    val words: Words?,
    val spoken: String,
) {
    /** Null while hidden. */
    class Words(val name: String?, val what: String, val until: String?, val sharedAt: Instant?, val sharedText: String?)

    companion object {
        /** Unknown kinds come from a newer app and are shown neutrally. */
        private val kinds = mapOf(
            "AWAKE" to R.string.status_awake,
            "SLEEPING" to R.string.status_sleeping,
            "BUSY" to R.string.status_busy,
            "MISSING_YOU" to R.string.status_missing_you,
            "FREE_FOR_CALL" to R.string.status_free_for_call,
            "IN_MEETING" to R.string.status_in_meeting,
            "STUDYING" to R.string.status_studying,
            "FOCUSING" to R.string.status_focusing,
            "ON_MY_WAY" to R.string.status_on_my_way,
            "TAKING_BREAK" to R.string.status_taking_break,
            "NEED_HUG" to R.string.status_need_hug,
            "THINKING_OF_YOU" to R.string.status_thinking_of_you,
            "LOVE_YOU" to R.string.status_love_you,
            "EATING" to R.string.status_eating,
            "WORKING_OUT" to R.string.status_working_out,
            "WATCHING" to R.string.status_watching,
            "UNWELL" to R.string.status_unwell,
        )

        /** The partner plans around the end of these. Same as StatusKind.hasEnd in Dart. */
        private val withEnd = setOf(
            "BUSY", "IN_MEETING", "STUDYING", "FOCUSING", "FREE_FOR_CALL", "ON_MY_WAY", "TAKING_BREAK", "EATING", "WORKING_OUT", "WATCHING",
        )

        /** For moments without a pose of their own. Same as Pose.of in Dart. */
        private val poses = mapOf(
            "THINKING_OF_YOU" to "missing_you", "LOVE_YOU" to "heart_hug", "EATING" to "taking_break", "WORKING_OUT" to "on_my_way",
            "WATCHING" to "phone", "UNWELL" to "need_hug",
        )

        fun load(context: Context, look: WidgetLook): WidgetContent {
            val store = WidgetStore(context)
            val snapshot = store.snapshot()
            val blush = MolyTokens.palettes.getValue("blush")
            if (store.hidden || snapshot == null) {
                // Says nothing about anybody: no name, no time, no character, no chosen design.
                val heart = context.assets.open("flutter_assets/assets/images/icon_moly.webp").use(BitmapFactory::decodeStream)
                val words = if (store.hidden) null else Words(null, context.getString(R.string.widget_open), null, null, null)
                return WidgetContent(HEARTS, null, blush, true, heart, words, words?.what ?: context.getString(R.string.app_name))
            }

            val now = Instant.now()
            val status = snapshot.statusAt(now)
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

            val what = context.getString(status?.let { kinds[it.kind] ?: R.string.status_unknown } ?: R.string.status_none)
            val until = status?.takeIf { it.kind in withEnd }?.let { context.time(R.string.until, it.expiresAt.minus(snapshot.serverAhead)) }
            val shared = status?.createdAt?.minus(snapshot.serverAhead)
            val sharedText = shared?.let { context.time(R.string.shared_at, it) }
            val pose = when {
                status == null || design.resting == "heart_hug" && status.kind == "MISSING_YOU" -> design.resting
                status.kind in kinds -> poses[status.kind] ?: status.kind.lowercase()
                else -> "neutral"
            }
            return WidgetContent(
                design, tint, palette, plain, picture(store.artDirectory, snapshot.lookKey, pose),
                Words(snapshot.name.takeIf { look.showName }, what, until, shared, sharedText),
                listOfNotNull(snapshot.name.takeIf { look.showName }, what, until, sharedText).joinToString(". "),
            )
        }

        private val HEARTS = Design(
            "hearts", 0, "hearts", 800f, 600f, 380f, 800f, 200f, 560f, 1200f, 180f, 400f, null, "",
            centered = true, divider = false, flat = true, front = false,
        )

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
