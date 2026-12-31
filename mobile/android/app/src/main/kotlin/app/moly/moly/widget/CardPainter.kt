package app.moly.moly.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.text.TextPaint
import android.text.TextUtils
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import app.moly.moly.R
import java.util.concurrent.ConcurrentHashMap

/**
 * A finished card: a picture with everything that stands still. Two things lie on top of it, because a picture can't do
 * them: an age that counts, and a button that sends. All places are in dp.
 */
class Painted(val picture: Bitmap, val age: Age?, val button: Button?) {
    /** @param after what follows in the same line, like until when it lasts */
    class Age(val box: RectF, val size: Float, val ink: Color, val pill: Boolean, val middle: Boolean, val after: String?)

    class Button(val box: RectF, val corner: Float)
}

/**
 * Paints a widget with the same places, sizes and letters as CardView in WidgetCard.swift and WidgetPicture in Dart. It is
 * painted, because a home screen can show no letters but the phone's own.
 *
 * @param counts whether this home screen can show an age that counts. Otherwise the card says when it was shared.
 */
class CardPainter(
    private val context: Context, private val content: WidgetContent, private val wide: Boolean,
    private val width: Float, private val height: Float, private val counts: Boolean,
) {
    private val words = content.words

    /** How much larger than usual this person reads. */
    private val reading = context.resources.configuration.fontScale

    /** How small a line may get before something is cut off: three fifths of its usual size, however large this person reads. */
    private val least = 0.6f / maxOf(1f, reading)

    /** A name that somebody chose themself can be longer than what Moly says. */
    private fun least(text: String?) = if (text == words.says) least * 0.5f / 0.6f else least

    /** Names and days grow less than what is said. */
    private val lesser = minOf(1f, 1.3f / reading)
    private val k = (width / if (wide) 344 else 164).coerceIn(0.85f, 1.25f)
    private val card = RectF(0f, 0f, width, height)
    private lateinit var canvas: Canvas
    private var age: Painted.Age? = null
    private var button: Painted.Button? = null

    /** @param scale how many pixels a dp gets
     *  @param corner as round as everything else on this home screen */
    fun paint(scale: Float, corner: Float): Painted {
        val picture = Bitmap.createBitmap((width * scale).toInt(), (height * scale).toInt(), Bitmap.Config.ARGB_8888)
        canvas = Canvas(picture).apply { scale(scale, scale) }
        canvas.clipPath(Path().apply { addRoundRect(card, corner, corner, Path.Direction.CW) })
        if (content.design == null) closed() else open(content.design)
        // A thin light edge, so the card stands out from any wallpaper.
        val edge = RectF(0.5f, 0.5f, width - 0.5f, height - 0.5f)
        canvas.drawRoundRect(edge, corner, corner, line(Color(0x33FFFFFF)))
        return Painted(picture, age, button)
    }

    /** Says nothing about anybody: no name, no time, no character, no chosen design. */
    private fun closed() {
        canvas.drawColor(content.palette.widget.toArgb())
        val text = if (content.hidden) 0f else 13 * reading * 1.2f + 6
        val side = minOf(84f, height - 32 - text)
        val top = (height - side - text) / 2
        picture("icon_moly", width / 2 - side / 2, top, side)
        if (content.hidden) return
        write(content.spoken, 13f, BOLD, 16f, top + side + 6 + 13 * reading * 0.6f, width - 32, content.palette.onWidget, middle = true)
    }

    private fun open(design: Design) {
        val scene = ScenePainter(context, design, wide, width, height)
        val palette = content.palette
        val captioned = !wide && !design.centered
        val ink = if (content.plain || captioned) palette.onWidget else design.ink ?: palette.onWidget
        scene.paint(canvas, content.figure, content.tint?.widget, palette.widget.takeIf { content.plain })
        if (design.flat && !content.calm) hearts(ink)

        if (captioned) return little(design, ink)
        // Cutting off the sides moves the words towards the edge. They keep their distance.
        val talks = wide && !content.calm
        val room = when {
            talks -> roomy(design)
            else -> RectF(design.textX, design.textY, design.textX + design.textWidth, design.textY + design.textHeight)
                .apply { if (!wide) inset(0f, -10f) }
        }
        val area = RectF(
            if (wide) maxOf(scene.x(room.left), 14f) else 10f, scene.y(room.top),
            if (wide) minOf(scene.x(room.right), width - 14) else width - 10, scene.y(room.bottom),
        )
        val paper = palette.widget.copy(alpha = 0.85f)
        if (talks) {
            val sign = sign(design)
            val (small, large) = 13 * k * lesser to 14 * k * lesser
            if (words.days != null && sign != null) {
                corner(paper, sign, daysWidth(words.days, small)) { x, y -> days(words.days, small, x, y, palette.onWidget, palette.widget) }
            }
            if (design.centered) corner(paper, Sign.TOP_LEFT, whoWidth(large)) { x, y -> who(large, x, y, width / 2, palette.onWidget) }
        }
        when {
            design.centered && talks -> row(area, Panel(palette.onWidget, fill = paper))
            design.centered -> sideBySide(area, ink)
            talks -> talk(
                area, ink, Panel(ink, onPaper = design.ink == ON_PAPER), if (sign(design) == null) Measure.ROOMY else Measure.USUAL,
                if (design.centreX > design.textX + design.textWidth / 2) Tail.RIGHT else Tail.LEFT,
            )
            else -> beside(area, ink)
        }
    }

    // The parts. Large text first drops the name, then the bubble and the button, and only then gets smaller.

    /**
     * Like a chat: whose widget it is, what they say in a bubble that points at them, and a hug to send back, or a "hi"
     * where nobody has said anything yet. The bubble and the button are equally wide, whatever is said.
     */
    private fun talk(area: RectF, ink: Color, panel: Panel, m: Measure, tail: Tail) {
        val u = minOf(1.16f * k, area.height() / m.height)
        // On a narrow paper the drawing makes room for the words.
        val narrow = minOf(1f, area.width() / (152 * u))
        val chip = words.days?.takeIf { m == Measure.ROOMY }
        val large = m.name * u * lesser
        val first = maxOf(large * reading, if (chip == null) 0f else 21 * u) + u
        val bubble = saysHeight(u, narrow, m)
        val tap = maxOf(m.button * u, m.button * u * 0.53f * 1.2f * reading)
        val gap = m.gap * u
        val all = area.height() + 0.5f
        val name = first + gap + bubble + gap + tap <= all
        val sends = bubble + gap + tap <= all
        if (!sends && bubble > all) return beside(area, ink)

        var y = area.centerY() - (bubble + (if (name) first + gap else 0f) + if (sends) gap + tap else 0f) / 2
        if (name) {
            val x = area.left + m.inset * u
            val end = area.right - m.inset * 0.3f * u
            val middle = y + (first - u) / 2
            if (m == Measure.ROOMY) {
                val time = 12.5f * u / maxOf(1f, reading) // makes room for the name
                val side = chip?.let { daysWidth(it, time) + 16 * u } ?: 0f
                val room = end - x - if (chip == null) 0f else side + 12 * u
                // A long name and its heart become smaller together.
                val sizes = generateSequence(large) { it - u }.takeWhile { it * maxOf(1f, reading) >= 14 * u }
                who(sizes.firstOrNull { whoWidth(it) <= room } ?: sizes.last(), x, middle, room, ink)
                if (chip != null) {
                    val box = RectF(end - side, middle - 10.5f * u, end, middle + 10.5f * u)
                    canvas.drawRoundRect(box, 10.5f * u, 10.5f * u, fill(panel.fill))
                    days(chip, time, box.left + 8 * u, middle, panel.ink, DUSK)
                }
            } else {
                // Where there is most room, a heart in the scene begins before the bubble ends.
                who(large, x, middle, if (area.width() > 155 * k) 146 * k else end - x, ink)
            }
            y += first + gap
        }
        says(RectF(area.left, y, area.right, y + bubble), u, narrow, panel, m, tail)
        if (sends) button(RectF(area.left, y + bubble + gap, area.right, y + bubble + gap + tap), m.corner / m.button * tap, panel, tap)
    }

    private fun lineCount() = listOfNotNull(words.until, words.sharedAt).size

    private fun saysHeight(u: Float, narrow: Float, m: Measure): Float {
        val text = ((if (words.quiet) 15.5f else 16.5f) + 11.5f * lineCount()) * u * maxOf(0.9f, narrow) * 1.15f * reading
        return if (words.quiet) maxOf(m.bubble * u, 8 * u + maxOf(35 * u * narrow, text)) else maxOf(52 * u, 12 * u + maxOf(38 * u * narrow, text))
    }

    private fun says(box: RectF, u: Float, narrow: Float, panel: Panel, m: Measure, tail: Tail) {
        bubble(box, panel, tail.takeIf { !words.quiet }, m.round * u)
        val side = (if (words.quiet) 35 else 38) * u * narrow
        val left = box.left + 10 * u * narrow
        drawing(left, box.centerY() - side / 2, side, panel.ink)
        val x = left + side + (if (words.quiet) 10 else 8) * u * narrow
        val large = (if (words.quiet) 15.5f else 16.5f) * u * maxOf(0.9f, narrow)
        val small = 11.5f * u * maxOf(0.9f, narrow)
        lines(
            x, box.centerY(), box.right - 10 * u * narrow - x,
            listOfNotNull(
                Line(words.says, large, BOLD, panel.ink),
                words.until?.let { Line(it, small, MEDIUM, soft(panel.ink)) },
                words.sharedAt?.let { Line(null, small, MEDIUM, soft(panel.ink)) },
            ),
        )
    }

    /** The same next to each other, where the partner sits in the middle. */
    private fun row(area: RectF, panel: Panel) {
        val k = minOf(k, area.width() / 280)
        val left = area.centerX() - 140 * k
        val box = RectF(left, area.centerY() - 19 * k, left + 160 * k, area.centerY() + 19 * k)
        bubble(box, panel, Tail.UP.takeIf { !words.quiet }, 15 * k)
        drawing(box.left + 9 * k, box.centerY() - 13 * k, 26 * k, panel.ink)
        val x = box.left + (9 + 26 + if (words.quiet) 8 else 6) * k
        lines(
            x, box.centerY(), box.right - 9 * k - x,
            listOfNotNull(
                Line(words.says, 13.5f * k, BOLD, panel.ink),
                words.sharedAt?.let { Line(null, 10 * k, MEDIUM, soft(panel.ink), after = words.until) },
            ),
            tall = box.height() - 6 * k,
        )
        button(RectF(box.right + 8 * k, box.top, box.right + 120 * k, box.bottom), 19 * k, panel, 26 * k)
    }

    /** A small widget: the partner, a name above the head, and at their feet what they say. */
    private fun little(design: Design, ink: Color) {
        val base = (if (content.tint == null && !content.plain) dusk(design) else null) ?: content.palette.widget
        val veil = Color.White.copy(alpha = if (ink.isLight) 0.04f else 0.5f)
        fun cloud(box: RectF, corner: Float) {
            canvas.drawRoundRect(box, corner, corner, fill(base))
            canvas.drawRoundRect(box, corner, corner, fill(veil))
        }
        if (words.name != null && reading < 1.5f) {
            val room = width - 2 * EDGE - 18 * k
            val high = 21 * k
            cloud(RectF(EDGE, EDGE, EDGE + minOf(whoWidth(12.5f * k), room) + 18 * k, EDGE + high), high / 2)
            who(12.5f * k, EDGE + 9 * k, EDGE + high / 2, room, ink)
        }
        val note = maxOf(38f, (if (words.quiet) 16 else 30) * reading + 10) * k
        val box = RectF(EDGE, height - EDGE - note, width - EDGE, height - EDGE)
        cloud(box, 15 * k)
        var x = box.left + 9 * k
        if (!content.calm) {
            drawing(x, box.centerY() - 15 * k, 30 * k, ink)
            x += 38 * k
        }
        val says = Line(words.says, (if (words.quiet) 13.5f else 14.5f) * k, BOLD, ink)
        lines(x, box.centerY(), box.right - 9 * k - x, listOfNotNull(says, second(11 * k, ink)))
    }

    /** Where there is only room for one more line: until when, or else how long ago. */
    private fun second(size: Float, ink: Color, height: Float = 1.15f) = when {
        words.until != null -> Line(words.until, size, MEDIUM, soft(ink), height)
        words.sharedAt != null -> Line(null, size, MEDIUM, soft(ink), height)
        else -> null
    }

    /** Below a partner in the middle, where the widget is small or without decoration. */
    private fun sideBySide(area: RectF, ink: Color) {
        var side = if (content.calm) 0f else (if (wide) 30 else 22) * k
        val named = if (words.name != null && words.sharedAt != null && wide) "${words.name} · ${words.says}" else null
        val size = (if (wide) 14 else 13) * k
        val room = area.width() - if (side == 0f) 0f else side + 6 * k
        val says = named?.takeIf { widthOf(it, size, BOLD) <= room } ?: words.says
        val all = listOfNotNull(
            Line(says, size, BOLD, ink, 1.2f),
            if (wide) words.sharedAt?.let { Line(null, 12 * k, MEDIUM, ink, 1.2f, words.until) } else second(10.5f * k, ink, 1.1f),
        )
        val tall = area.height() - if (reading > 1) 16 * k else 0f
        if (content.calm) return lines(area.left, area.centerY(), area.width(), all, middle = true, tall)
        val text = minOf(room, (if (reading > 1) all.fitted(room, tall) else all).maxOf { widthOf(it) })
        side = minOf(side, area.height())
        val x = area.centerX() - (side + 6 * k + text) / 2
        drawing(x, area.centerY() - side / 2, side, ink)
        lines(x + side + 6 * k, area.centerY(), text + 1, all, tall = tall)
    }

    /** Without decoration, and for very large text: all words below each other. */
    private fun beside(area: RectF, ink: Color) {
        val natural = letters(1f / reading, BOLD, ink).run { descent() - ascent() }
        fun choice(name: Boolean, s: Float): Pair<Float, () -> Unit> {
            val what = wrap(words.what, 19 * k * s, area.width())
            val rows = listOfNotNull(
                (13 * k * reading).takeIf { name },
                *what.map { 19 * k * s * natural * reading }.toTypedArray(),
                words.until?.let { 13 * k * s * natural * reading },
                words.sharedAt?.let { 12 * k * s * natural * reading + 4 },
            )
            val all = rows.sum() + 4 * (rows.size - what.size).coerceAtLeast(0)
            return (if (what.size > 2) Float.MAX_VALUE else all) to {
                var y = area.centerY() - all / 2
                var row = 0
                fun next(gap: Float = 4f, write: (Float) -> Unit) = rows[row++].let { write(y + it / 2); y += it + gap }
                if (name) next { title(13 * k, area.left, it, area.width(), ink) }
                what.forEachIndexed { i, text ->
                    next(if (i < what.lastIndex) 0f else 4f) { write(text, 19 * k * s, BOLD, area.left, it, area.width(), ink) }
                }
                words.until?.let { next { y -> write(it, 13 * k * s, MEDIUM, area.left, y, area.width(), ink) } }
                if (words.sharedAt != null) next { ago(12 * k * s, area.left, it, area.width(), ink, pill = true) }
            }
        }
        val first = choice(true, 1f)
        if (first.first <= area.height()) return first.second()
        val smaller = generateSequence(1f) { it - 0.05f }.takeWhile { it >= 0.45f }.map { choice(false, it) }
        (smaller.firstOrNull { it.first <= area.height() } ?: smaller.last()).second()
    }

    /**
     * Sends a hug, or says hi, right from here where the server takes it. Elsewhere a tap opens Moly, which can send
     * something too.
     *
     * @param h the height that the words and the drawing are made for
     */
    private fun button(box: RectF, corner: Float, panel: Panel, h: Float) {
        val sent = content.sent?.arrived == true
        val round = minOf(corner, box.height() / 2)
        canvas.drawRoundRect(box, round, round, fill(panel.tap.copy(alpha = panel.tap.alpha * if (sent) panel.used else 1f)))
        if (!sent) canvas.drawRoundRect(RectF(box).apply { inset(0.5f, 0.5f) }, round - 0.5f, round - 0.5f, line(panel.rim))
        val hi = content.kind == "HI"
        val name = if (hi) "gesture_hi" else "moment_needhug"
        val high = h * 0.88f
        val bear = high * aspect(name)
        val gap = h * if (hi) 0.28f else 0.23f
        val size = h * 0.53f / maxOf(1f, h * 0.53f * 1.2f * reading / box.height())
        val label = context.getString(content.label)
        val room = box.width() - h * 0.68f - bear - gap
        val text = minOf(widthOf(label, size, BOLD), room)
        val x = box.centerX() - (bear + gap + text) / 2
        picture(name, x, box.centerY() - high / 2, high)
        write(label, size, BOLD, x + bear + gap, box.centerY(), text + 0.5f, panel.link)
        if (content.canSend && !sent) button = Painted.Button(box, round)
    }

    // Small pieces.

    /** One line of words, or with no [text] how long ago. */
    private inner class Line(val text: String?, val size: Float, val weight: Int, val ink: Color, val height: Float = 1.15f, val after: String? = null) {
        /** As high as its letters need. Baloo asks for far more room above and below them. */
        fun high() = size * height * reading
        fun times(s: Float) = Line(text, size * s, weight, ink, height, after)
    }

    private fun List<Line>.high() = sumOf { it.high().toDouble() }.toFloat()

    /** For large text: each line as large as its words can be, but never larger than what is said above it. */
    private fun List<Line>.fitted(room: Float, tall: Float): List<Line> {
        val each = map { it.times((room / widthOf(it)).coerceIn(least(it.text), 1f)) }
        val quieter = each.map { if (it === each[0]) it else it.times(minOf(1f, each[0].size * 0.8f / it.size)) }
        return quieter.map { it.times(minOf(1f, tall / quieter.high())) }
    }

    private fun widthOf(line: Line) = if (line.text != null) widthOf(line.text, line.size, line.weight) else agoWidth(line.size, line.after)

    /** Below each other, around the height [centre]. @param tall how much room there is for large text */
    private fun lines(x: Float, centre: Float, room: Float, lines: List<Line>, middle: Boolean = false, tall: Float = Float.MAX_VALUE) {
        val all = if (reading > 1) lines.fitted(room, tall) else lines
        var y = centre - all.high() / 2
        for (line in all) {
            val at = y + line.high() / 2
            if (line.text != null) write(line.text, line.size, line.weight, x, at, room, line.ink, middle)
            else ago(line.size, x, at, room, line.ink, line.after, middle = middle)
            y += line.high()
        }
    }

    /** The phone's own letters are a little larger than Baloo's. */
    private fun agoSize(size: Float) = size * 0.92f

    private fun agoWidth(size: Float, after: String?): Float {
        if (!counts) return widthOf(after ?: words.sharedText!!, size, MEDIUM)
        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply { textSize = agoSize(size) * reading; typeface = PHONE }
        return paint.measureText("59m" + context.getString(R.string.ago) + (after?.let { " · $it" } ?: "")) + 2
    }

    /** Leaves room for the age, which the home screen itself keeps right. See [ageView]. */
    private fun ago(size: Float, x: Float, y: Float, room: Float, ink: Color, after: String? = null, pill: Boolean = false, middle: Boolean = false) {
        val inner = if (pill) room - 18 else room
        val fits = minOf(1f, inner / agoWidth(size, after)).coerceAtLeast(least)
        if (counts) {
            val high = if (pill) size * reading * 1.61f + 4 else size * reading * 1.15f + 10
            age = Painted.Age(RectF(x, y - high / 2, x + room, y + high / 2), agoSize(size) * reading * fits, ink, pill, middle, after)
            return
        }
        val text = after ?: words.sharedText!!
        if (pill) {
            val high = size * reading * 1.61f / 2 + 2
            val box = RectF(x, y - high, x + minOf(widthOf(text, size, MEDIUM), inner) + 18, y + high)
            canvas.drawRoundRect(box, high, high, fill(ink.copy(alpha = 0.14f)))
        }
        write(text, size, MEDIUM, if (pill) x + 9 else x, y, inner, ink, middle)
    }

    private fun letters(size: Float, weight: Int, ink: Color) = TextPaint(Paint.ANTI_ALIAS_FLAG or Paint.SUBPIXEL_TEXT_FLAG or Paint.LINEAR_TEXT_FLAG).apply {
        textSize = size * reading
        color = ink.toArgb()
        typeface = baloo(context, weight)
        isFakeBoldText = Build.VERSION.SDK_INT < 26 && weight >= BOLD
    }

    private fun widthOf(text: String, size: Float, weight: Int) = letters(size, weight, Color.Black).measureText(text)

    /** One line around the height [y]. It gets smaller before anything is cut off. */
    private fun write(text: String, size: Float, weight: Int, x: Float, y: Float, room: Float, ink: Color, middle: Boolean = false) {
        val paint = letters(size, weight, ink)
        paint.textSize *= minOf(1f, room / paint.measureText(text)).coerceAtLeast(least(text))
        val shown = if (paint.measureText(text) <= room + 0.5f) text else TextUtils.ellipsize(text, paint, room, TextUtils.TruncateAt.END).toString()
        val start = if (middle) x + (room - paint.measureText(shown)) / 2 else x
        val base = y - (paint.ascent() + paint.descent()) / 2
        // Baloo's letters are made of parts that overlap, and Android leaves notches where these meet. So the parts
        // become one shape, made large first because small outlines are rounded.
        val shape = Path()
        paint.textSize *= FINE
        paint.getTextPath(shown, 0, shown.length, 0f, 0f, shape)
        shape.transform(Matrix().apply { setScale(1 / FINE, 1 / FINE); postTranslate(start, base) })
        shape.op(shape, Path.Op.UNION)
        canvas.drawPath(shape, paint)
    }

    /** In rows that break between words only. */
    private fun wrap(text: String, size: Float, room: Float): List<String> {
        val rows = mutableListOf("")
        for (word in text.split(' ')) {
            val longer = if (rows.last().isEmpty()) word else "${rows.last()} $word"
            if (rows.last().isEmpty() || widthOf(longer, size, BOLD) <= room) rows[rows.lastIndex] = longer else rows += word
        }
        return rows
    }

    private val name get() = words.name ?: "Moly"

    private fun whoWidth(size: Float) = widthOf(name, size, BOLD) + size * (0.2f + 0.74f * reading) + 1.5f

    /** Whose widget this is, with the heart from the name Moly. Returns where it ends. */
    private fun who(size: Float, x: Float, y: Float, room: Float, ink: Color): Float {
        val heart = size * 0.74f * reading
        val gap = size * 0.2f + 1.5f
        val text = minOf(widthOf(name, size, BOLD), room - heart - gap)
        write(name, size, BOLD, x, y, text + 0.5f, ink)
        heart(x + text + gap + heart / 2, y, heart, 10f, if (ink.isLight) PALE_HEART else HEART)
        return x + text + gap + heart
    }

    /** The same with how long it has been. A long name makes room for the rest. */
    private fun title(size: Float, x: Float, y: Float, room: Float, ink: Color) {
        val gap = size * 0.2f + 1.5f
        val days = words.days
        val end = who(size, x, y, if (days == null) room else room - gap - widthOf(days, size, SEMIBOLD), ink)
        if (days != null) write(days, size, SEMIBOLD, end + gap, y, room, ink)
    }

    private fun daysWidth(days: String, size: Float) = size * reading + size * 0.34f + widthOf(days, size, BOLD)

    /** How long the two have been together, with a small calendar. */
    private fun days(days: String, size: Float, x: Float, y: Float, ink: Color, paper: Color) {
        val side = size * reading
        val color = fill(if (ink.isLight) PALE_HEART else HEART)
        val holes = fill(paper)
        val middle = x + side / 2
        fun block(cx: Float, cy: Float, w: Float, h: Float, round: Float, paint: Paint) =
            canvas.drawRoundRect(RectF(cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2), round, round, paint)
        block(middle, y + side * 0.06f, side, side * 0.88f, side * 0.2f, color)
        for (i in listOf(-1, 1)) block(middle + i * side * 0.225f, y - side * 0.42f, side * 0.13f, side * 0.24f, side * 0.065f, color)
        block(middle, y - side * 0.13f, side, side * 0.08f, 0f, holes)
        for (row in listOf(-1, 1)) for (i in -1..1) canvas.drawCircle(middle + i * side * 0.25f, y + side * (0.21f + row * 0.12f), side * 0.07f, holes)
        write(days, size, BOLD, x + side + size * 0.34f, y, width, ink)
    }

    private enum class Sign { TOP_LEFT, TOP_RIGHT, BOTTOM_RIGHT }

    /** A paper tag in a corner of the scene. */
    private fun corner(paper: Color, sign: Sign, wide: Float, write: (Float, Float) -> Unit) {
        val w = wide + 18
        val h = 13 * k * lesser * reading + 9
        val x = if (sign == Sign.TOP_LEFT) 10f else width - 10 - w
        val y = if (sign == Sign.BOTTOM_RIGHT) height - 10 - h else 10f
        canvas.drawRoundRect(RectF(x, y, x + w, y + h), h / 2, h / 2, fill(paper))
        write(x + 9, y + h / 2)
    }

    /** The corner for the days, where it covers neither a face nor any words. Null where they stand next to the name. */
    private fun sign(design: Design) = when (design.id) {
        "pink_heart", "simple", "window_seat" -> Sign.BOTTOM_RIGHT
        "love_letter", "bloom", "night_garden" -> Sign.TOP_RIGHT
        "moonlight" -> null
        else -> Sign.TOP_LEFT
    }

    /** About what shines through a panel on a dark scene. */
    private fun dusk(design: Design) = when (design.id) {
        "moonlight" -> DUSK
        "heart_locket" -> Color(0xFF740836)
        else -> null
    }

    /**
     * Where a full widget puts its words: as far from the edge of the scene, or of the paper, on every side. In the
     * moonlight they begin next to the cat, and where the partner sits in the middle they are below.
     */
    private fun roomy(design: Design): RectF {
        fun at(x: Float, y: Float, width: Float, height: Float) = RectF(x, y, x + width, y + height)
        return when (design.id) {
            "pink_heart", "simple" -> at(70f, 86f, 800f, 676f)
            "moonlight" -> at(791f, 92f, 755f, 610f)
            "postcard" -> at(778f, 113f, 700f, 595f)
            "window_seat" -> at(149f, 152f, 607f, 512f)
            "love_letter" -> at(150f, 134f, 612f, 536f)
            "storybook" -> at(862f, 108f, 648f, 594f)
            "heart_locket" -> at(900f, 100f, 634f, 600f)
            else -> at(100f, 580f, 1400f, 190f)
        }
    }

    /** The drawing that belongs to what is said, in a square. One of them is wider than it is high. */
    private fun drawing(x: Float, y: Float, side: Float, ink: Color) {
        words.emoji?.let { emoji ->
            // Not every phone draws them equally wide.
            val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply { textSize = side * 0.8f }
            paint.textSize *= minOf(1f, side * 0.94f / paint.measureText(emoji))
            canvas.drawText(emoji, x + (side - paint.measureText(emoji)) / 2, y + (side - paint.ascent() - paint.descent()) / 2, paint)
            return
        }
        val high = side / maxOf(1f, aspect(words.picture))
        picture(words.picture, x, y + (side - high) / 2, high)
        if (!words.quiet) return
        canvas.save() // the letter is asleep
        canvas.rotate(-6f, x + side * 0.92f, y + side * 0.06f)
        write("z", side * 0.32f / reading, BOLD, x + side * 0.72f, y + side * 0.06f, side * 0.4f, ink, middle = true)
        canvas.restore()
    }

    private fun open(picture: String, options: BitmapFactory.Options) =
        context.assets.open("flutter_assets/assets/images/$picture.webp").use { BitmapFactory.decodeStream(it, null, options) }

    private fun aspect(picture: String) = BitmapFactory.Options().apply { inJustDecodeBounds = true; open(picture, this) }.run { outWidth / outHeight.toFloat() }

    private fun picture(name: String, x: Float, y: Float, high: Float) {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        open(name, options)
        val wide = high * options.outWidth / options.outHeight
        // Halved until it is less than twice as sharp as needed, or its outlines would flicker.
        val pixels = high * context.resources.displayMetrics.density
        options.inSampleSize = generateSequence(1) { it * 2 }.first { options.outHeight / (it * 2) < pixels }
        options.inJustDecodeBounds = false
        val bitmap = open(name, options) ?: return
        canvas.drawBitmap(bitmap, null, RectF(x, y, x + wide, y + high), ScenePainter.SMOOTH)
        bitmap.recycle()
    }

    private fun fill(color: Color) = Paint(Paint.ANTI_ALIAS_FLAG).apply { this.color = color.toArgb() }

    private fun line(color: Color) = fill(color).apply { style = Paint.Style.STROKE; strokeWidth = 1f }

    /** For the quieter lines. */
    private fun soft(ink: Color) = ink.copy(alpha = 0.85f)

    private fun heart(x: Float, y: Float, side: Float, turn: Float, color: Color) {
        val place = Matrix().apply { setTranslate(-12f, -12.2f); postScale(side / 21, side / 21); postRotate(turn); postTranslate(x, y) }
        // Rounds the tip and the notch a little.
        val round = fill(color).apply { style = Paint.Style.FILL_AND_STROKE; strokeWidth = side / 21; strokeJoin = Paint.Join.ROUND }
        canvas.drawPath(Path(HEART_SHAPE).apply { transform(place) }, round)
    }

    /** A few quiet hearts, so that a plain background isn't empty: from the left, from the top, how large, how far turned. */
    private fun hearts(ink: Color) {
        val color = (if (ink.isLight) Color.White else HEART).copy(alpha = 0.28f)
        val places = if (wide) listOf(
            floatArrayOf(0.52f, 0.17f, 0.075f, -14f), floatArrayOf(0.60f, 0.42f, 0.045f, 12f), floatArrayOf(0.95f, 0.14f, 0.06f, 16f),
            floatArrayOf(0.575f, 0.76f, 0.05f, -8f), floatArrayOf(0.955f, 0.84f, 0.04f, -16f),
        ) else listOf(floatArrayOf(0.88f, 0.15f, 0.07f, 14f), floatArrayOf(0.09f, 0.44f, 0.05f, -14f), floatArrayOf(0.94f, 0.47f, 0.04f, 12f))
        for ((x, y, side, turn) in places) heart(x * width, y * height, side * height * 1.75f, turn, color)
    }

    private enum class Tail { LEFT, RIGHT, UP }

    /** A speech bubble. Its small tail stands out of it and points at who is talking. */
    private fun bubble(box: RectF, panel: Panel, tail: Tail?, radius: Float) {
        val round = minOf(radius, box.height() / 2)
        val shape = Path().apply { addRoundRect(box, round, round, Path.Direction.CW) }
        if (tail != null) {
            // Drawn upwards from a point on the edge, and turned to its side.
            val point = Path().apply {
                moveTo(-9f, 2f)
                lineTo(-9f, 0f)
                quadTo(-1.5f, -1.5f, 0f, -10f)
                quadTo(1.5f, -1.5f, 9f, 0f)
                lineTo(9f, 2f)
                close()
            }
            val y = box.top + box.height() * 0.42f
            point.transform(Matrix().apply {
                when (tail) {
                    Tail.UP -> setTranslate(box.left + box.width() * 0.86f, box.top)
                    Tail.RIGHT -> { setRotate(90f); postTranslate(box.right, y) }
                    Tail.LEFT -> { setRotate(-90f); postTranslate(box.left, y) }
                }
            })
            shape.op(point, Path.Op.UNION)
        }
        canvas.drawPath(shape, fill(panel.fill))
        canvas.drawPath(shape, line(panel.line))
    }

    /** How large the parts of the chat are, before they are made to fit. */
    private class Measure(val name: Float, val inset: Float, val gap: Float, val bubble: Float, val round: Float, val button: Float, val corner: Float, val height: Float) {
        companion object {
            val USUAL = Measure(name = 21f, inset = 0f, gap = 5f, bubble = 52f, round = 17f, button = 26f, corner = 13f, height = 117f)

            /** After the owner's picture of Moonlight: the days next to the name, and a large button. */
            val ROOMY = Measure(name = 22f, inset = 8f, gap = 7.5f, bubble = 43f, round = 13.5f, button = 33f, corner = 14.5f, height = 129f)
        }
    }

    /** What the bubble and the button are made of. The scene shines through a little. On a dark one the button is pink. */
    private class Panel(val ink: Color, fill: Color? = null, onPaper: Boolean = false) {
        private val dark = ink.isLight
        val fill = fill ?: Color.White.copy(alpha = if (dark) 0.17f else if (onPaper) 0.62f else 0.5f)
        val line = if (dark) Color.Transparent else HEART.copy(alpha = 0.24f)
        val tap = if (dark) Color(0xFFFFB7DA) else this.fill
        val link = if (dark) Color(0xFF431D3E) else Color(0xFFC20030)
        val rim = if (dark) Color.Transparent else if (onPaper || fill != null) HEART.copy(alpha = 0.4f) else Color.White.copy(alpha = 0.9f)

        /** How much of the button is left once it was used. */
        val used = if (dark) 0.72f else 0.5f
    }

    private companion object {
        const val MEDIUM = 500
        const val SEMIBOLD = 600
        const val BOLD = 700

        /** How much larger than its size the outline of a word is made. */
        const val FINE = 16f

        /** From the edge of a small widget to the name and to what it says. */
        const val EDGE = 9f

        val HEART = Color(0xFFF70868)
        val PALE_HEART = Color(0xFFFF9CC9)
        val DUSK = Color(0xFF69448A)

        /** This nearly black ink is only used where the words stand on painted paper. */
        val ON_PAPER = Color(0xFF292519)
        val PHONE: Typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)

        val Color.isLight get() = 0.3f * red + 0.59f * green + 0.11f * blue > 0.6f

        val HEART_SHAPE = Path().apply {
            moveTo(12f, 20.9f)
            cubicTo(11.2f, 20.9f, 10.5f, 20.4f, 9.8f, 19.8f)
            cubicTo(5f, 15.8f, 2f, 12.5f, 2f, 8.7f)
            cubicTo(2f, 5.5f, 4.4f, 3.2f, 7.4f, 3.2f)
            cubicTo(9.4f, 3.2f, 11f, 4.2f, 12f, 5.8f)
            cubicTo(13f, 4.2f, 14.6f, 3.2f, 16.6f, 3.2f)
            cubicTo(19.6f, 3.2f, 22f, 5.5f, 22f, 8.7f)
            cubicTo(22f, 12.5f, 19f, 15.8f, 14.2f, 19.8f)
            cubicTo(13.5f, 20.4f, 12.8f, 20.9f, 12f, 20.9f)
            close()
        }

        private val fonts = ConcurrentHashMap<Int, Typeface>()

        /** Moly's own letters. One file holds every weight, which phones before Android 8 can't choose from. */
        fun baloo(context: Context, weight: Int): Typeface = fonts.getOrPut(weight) {
            val file = "flutter_assets/assets/fonts/Baloo2.ttf"
            if (Build.VERSION.SDK_INT < 26) Typeface.createFromAsset(context.assets, file)
            else Typeface.Builder(context.assets, file).setFontVariationSettings("'wght' $weight").build()
        }
    }
}
