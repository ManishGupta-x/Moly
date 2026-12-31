// GENERATED from theme.json by design-system/scripts/generate.mjs. Do not edit.
package app.moly.moly.widget

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

class Palette(val level: Int, val widget: Color, val onWidget: Color)

/** Where things go on a widget, in pixels of a 1600 x 800 picture. [ink] is null when the palette decides. */
class Design(
    val id: String, val level: Int, val fallback: String,
    val centreX: Float, val feetY: Float, val size: Float, val clip: Float,
    val textX: Float, val textY: Float, val textWidth: Float, val textHeight: Float, val smallX: Float,
    val ink: Color?, val resting: String, val centered: Boolean, val divider: Boolean, val flat: Boolean, val front: Boolean,
)

object MolyTokens {
    val palettes = mapOf(
        "blush" to Palette(0, Color(0xFFF8D9DF), Color(0xFF542339)),
        "lavender" to Palette(0, Color(0xFFE7DBFA), Color(0xFF35234F)),
        "sage" to Palette(0, Color(0xFFD8EAD6), Color(0xFF1F3A2B)),
        "midnight" to Palette(0, Color(0xFF332D4A), Color(0xFFF4ECFF)),
        "picnic" to Palette(1, Color(0xFFFFDCC6), Color(0xFF4E2412)),
        "cafe" to Palette(1, Color(0xFFD5E5F1), Color(0xFF1D3244)),
        "rose" to Palette(1, Color(0xFFFFD4E2), Color(0xFF4F1830)),
        "starglow" to Palette(1, Color(0xFF2C3659), Color(0xFFF3F0E6)),
        "cherry" to Palette(2, Color(0xFFFBDCE4), Color(0xFF4B1F33)),
        "ocean" to Palette(2, Color(0xFFCFE8EA), Color(0xFF12363E)),
        "autumn" to Palette(2, Color(0xFFF6DDBD), Color(0xFF44240F)),
        "winter" to Palette(2, Color(0xFF2F3E58), Color(0xFFEAF2FF)),
    )
    val momentPalettes = mapOf("AWAKE" to "blush", "MISSING_YOU" to "blush", "NEED_HUG" to "blush", "SLEEPING" to "midnight", "FOCUSING" to "midnight", "BUSY" to "lavender", "IN_MEETING" to "lavender", "STUDYING" to "lavender", "FREE_FOR_CALL" to "sage", "ON_MY_WAY" to "sage", "TAKING_BREAK" to "sage", "THINKING_OF_YOU" to "blush", "LOVE_YOU" to "blush", "EATING" to "sage", "WORKING_OUT" to "sage", "WATCHING" to "lavender", "UNWELL" to "lavender")
    val designs = listOf(
        Design("pink_heart", 0, "pink_heart", 1180f, 745f, 770f, 800f, 100f, 80f, 660f, 640f, 780f, Color(0xFF4A2036), "heart_hug", centered = false, divider = false, flat = false, front = false),
        Design("moonlight", 0, "moonlight", 465f, 715f, 716f, 800f, 900f, 80f, 600f, 640f, 70f, Color(0xFFFFFFFF), "phone", centered = false, divider = true, flat = false, front = true),
        Design("bloom", 0, "bloom", 800f, 625f, 500f, 560f, 250f, 620f, 1100f, 170f, 400f, Color(0xFF4A2036), "neutral", centered = true, divider = false, flat = false, front = true),
        Design("postcard", 0, "postcard", 420f, 650f, 580f, 800f, 800f, 100f, 690f, 600f, 60f, Color(0xFF292519), "neutral", centered = false, divider = false, flat = false, front = false),
        Design("simple", 0, "simple", 1210f, 742f, 730f, 800f, 90f, 70f, 780f, 660f, 800f, null, "neutral", centered = false, divider = false, flat = true, front = false),
        Design("window_seat", 1, "pink_heart", 1180f, 740f, 740f, 800f, 150f, 170f, 610f, 470f, 780f, Color(0xFF292519), "neutral", centered = false, divider = false, flat = false, front = true),
        Design("love_letter", 1, "postcard", 1180f, 740f, 680f, 800f, 150f, 150f, 610f, 500f, 780f, Color(0xFF292519), "neutral", centered = false, divider = false, flat = false, front = true),
        Design("storybook", 2, "postcard", 450f, 690f, 600f, 800f, 870f, 140f, 570f, 500f, 60f, Color(0xFF292519), "neutral", centered = false, divider = false, flat = false, front = false),
        Design("heart_locket", 2, "moonlight", 450f, 720f, 680f, 800f, 850f, 90f, 640f, 620f, 60f, Color(0xFFFFFFFF), "neutral", centered = false, divider = false, flat = false, front = true),
        Design("night_garden", 2, "moonlight", 800f, 620f, 600f, 800f, 250f, 620f, 1100f, 170f, 400f, Color(0xFFFFFFFF), "neutral", centered = true, divider = false, flat = false, front = false),
    ).associateBy(Design::id)

    val radiusPanel = 24.dp
}
