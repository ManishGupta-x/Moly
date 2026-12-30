package app.moly.moly.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb

/**
 * The picture of a widget without any words: scene, character, and what stands in front of the character. The
 * designs are 1600 x 800 pictures. A home screen cell rarely has that shape, so a little is cut off at the sides or
 * stretched, never the character.
 */
class ScenePainter(private val context: Context, private val design: Design, wide: Boolean, private val width: Int, private val height: Int) {

    private val part = (HEIGHT * width / height).let { if (wide) it.coerceIn(1480f, WIDTH) else it.coerceIn(640f, 1000f) }
    private val left = if (wide) (WIDTH - part) / 2 else (design.smallX + 400 - part / 2).coerceIn(0f, WIDTH - part)
    private val sx = width / part
    private val sy = height / HEIGHT

    /** Where the words go, in pixels of this picture. */
    val text = RectF(
        (design.textX - left) * sx, design.textY * sy,
        (design.textX + design.textWidth - left) * sx, (design.textY + design.textHeight) * sy,
    )

    /** @param tint recolours the scene, null keeps the colours it was painted in
     *  @param plain a single colour instead of the scene */
    fun paint(figure: Bitmap?, tint: Color?, plain: Color?, radius: Float, caption: Pair<RectF, Color>?): Bitmap {
        val picture = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(picture)
        val card = RectF(0f, 0f, width.toFloat(), height.toFloat())
        canvas.clipPath(Path().apply { addRoundRect(card, radius, radius, Path.Direction.CW) })
        if (plain != null) canvas.drawColor(plain.toArgb()) else layer(canvas, "back", tint)
        if (figure != null) {
            val scale = minOf(sx, sy)
            val x = (design.centreX - left) * sx
            val top = design.feetY * sy - design.size * FEET * scale
            canvas.save()
            if (plain == null) canvas.clipRect(0f, 0f, card.right, design.clip * sy)
            canvas.drawBitmap(
                figure, null,
                RectF(x - design.size * scale / 2, top, x + design.size * scale / 2, top + design.size * scale), SMOOTH,
            )
            canvas.restore()
        }
        if (plain == null && design.front) layer(canvas, "front", tint)
        if (caption != null) {
            val (panel, color) = caption
            canvas.drawRoundRect(panel, radius * 0.7f, radius * 0.7f, Paint(SMOOTH).apply { this.color = color.copy(alpha = 0.93f).toArgb() })
        }
        // A thin light edge, so the card stands out from any wallpaper.
        val line = context.resources.displayMetrics.density
        canvas.drawRoundRect(
            RectF(line / 2, line / 2, width - line / 2, height - line / 2), radius, radius,
            Paint(SMOOTH).apply { style = Paint.Style.STROKE; strokeWidth = line; color = 0x33FFFFFF },
        )
        return picture
    }

    private fun layer(canvas: Canvas, name: String, tint: Color?) {
        val picture = context.assets.open("flutter_assets/assets/widgets/${design.id}_$name.webp").use(BitmapFactory::decodeStream)
        val paint = Paint(SMOOTH).apply { if (tint != null) colorFilter = recolour(tint) }
        canvas.drawBitmap(picture, null, RectF(-left * sx, 0f, (WIDTH - left) * sx, height.toFloat()), paint)
        picture.recycle()
    }

    /** Keeps how light every spot is and gives it the hue of [color]. The same numbers as _Recoloured in Dart. */
    private fun recolour(color: Color): ColorMatrixColorFilter {
        val light = 0.3f * color.red + 0.59f * color.green + 0.11f * color.blue
        val lively = 1 + LIVELIER / maxOf(
            0.05f,
            maxOf(color.red, color.green, color.blue) - minOf(color.red, color.green, color.blue),
        )
        fun row(channel: Float) = floatArrayOf(0.3f, 0.59f, 0.11f, 0f, (channel - light) * lively * 255)
        return ColorMatrixColorFilter(
            ColorMatrix(row(color.red) + row(color.green) + row(color.blue) + floatArrayOf(0f, 0f, 0f, 1f, 0f)),
        )
    }

    companion object {
        private const val WIDTH = 1600f
        private const val HEIGHT = 800f

        /** Where the feet are in every character picture, from the top. */
        private const val FEET = 960 / 1024f

        /** Most widget colours are so pale that a painting would turn grey without this. */
        private const val LIVELIER = 0.1f
        private val SMOOTH = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
    }
}
