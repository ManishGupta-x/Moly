package app.moly.moly.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import android.graphics.RectF
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb

/**
 * The picture of a widget without any words: scene, character, and what stands in front of the character. The
 * designs are 1600 x 800 pictures. A home screen cell rarely has that shape, so a little is cut off at the sides or
 * stretched, never the character. Same as `Place` in WidgetCard.swift.
 */
class ScenePainter(private val context: Context, private val design: Design, private val wide: Boolean, private val width: Float, private val height: Float) {

    private val part = (HEIGHT * width / height).let { if (wide) it.coerceIn(1480f, WIDTH) else it.coerceIn(640f, 1000f) }
    private val left = if (wide) (WIDTH - part) / 2 else (design.smallX + 400 - part / 2).coerceIn(0f, WIDTH - part)
    private val sx = width / part
    private val sy = height / HEIGHT

    fun x(painted: Float) = (painted - left) * sx

    fun y(painted: Float) = painted * sy

    /** @param tint recolours the scene, null keeps the colours it was painted in
     *  @param plain a single colour instead of the scene */
    fun paint(canvas: Canvas, figure: Bitmap?, tint: Color?, plain: Color?) {
        if (plain != null) canvas.drawColor(plain.toArgb()) else layer(canvas, "back", tint)
        if (figure != null) {
            // On a small widget the head stays clear of the name above it. Where a frame is painted around the partner,
            // they stay in it.
            val lower = !wide && design.id in setOf("pink_heart", "moonlight", "simple", "window_seat")
            val side = (if (lower) 660f else design.size) * minOf(sx, sy)
            val x = x(design.centreX)
            val top = y(if (lower) 740f else design.feetY) - side * FEET
            canvas.save()
            if (plain == null) canvas.clipRect(0f, 0f, width, y(design.clip))
            canvas.drawBitmap(figure, null, RectF(x - side / 2, top, x + side / 2, top + side), SMOOTH)
            canvas.restore()
        }
        if (plain == null && design.front) layer(canvas, "front", tint)
    }

    private fun layer(canvas: Canvas, name: String, tint: Color?) {
        val picture = context.assets.open("flutter_assets/assets/widgets/${design.id}_$name.webp").use(BitmapFactory::decodeStream)
        val paint = Paint(SMOOTH).apply { if (tint != null) colorFilter = recolour(tint) }
        // Zooms in on the right corner below, where a painted heart would otherwise be cut in half at the other side.
        val zoom = if (!wide && design.id == "pink_heart") 1.13f else 1f
        val right = x(WIDTH)
        canvas.drawBitmap(picture, null, RectF(right - WIDTH * sx * zoom, height * (1 - zoom), right, height), paint)
        picture.recycle()
    }

    /** Keeps how light every spot is and gives it the hue of [color]. The same numbers as _Recoloured in Dart. */
    private fun recolour(color: Color): ColorMatrixColorFilter {
        val light = 0.3f * color.red + 0.59f * color.green + 0.11f * color.blue
        val lively = 0.8f + LIVELIER / maxOf(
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
        val SMOOTH = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
    }
}
