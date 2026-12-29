package app.moly.moly.widget

import android.content.Context
import android.content.Intent
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.util.TypedValue
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.RemoteViews
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.action.clickable
import androidx.glance.appwidget.AndroidRemoteViews
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextAlign
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import app.moly.moly.R
import java.time.Duration
import java.time.Instant
import kotlin.math.ceil

/** One line of a widget. Sizes are in sp, so a person's text size counts. */
private sealed class Line(val size: Float, val lines: Int = 1) {
    class Words(val text: String, size: Float, val bold: Boolean = false, lines: Int = 1) : Line(size, lines)

    /** How long ago. The home screen itself keeps it right, see [ageView]. */
    class Age(size: Float, val pill: Boolean, val after: String?) : Line(size)

    object Divider : Line(0f)
}

/** The whole widget. Cells of a home screen come in many shapes, the card keeps close to the shape it was made for. */
@Composable
fun WidgetCard(content: WidgetContent, cell: DpSize, open: Intent) {
    val context = LocalContext.current
    val density = context.resources.displayMetrics.density
    val wide = cell.width >= 220.dp && cell.width / cell.height >= 1.05f
    val shape = if (wide) 1.48f..2.6f else 0.72f..1.35f
    val width = minOf(cell.width, cell.height * shape.endInclusive)
    val height = minOf(cell.height, cell.width / shape.start)

    // A picture as sharp as the screen, within what a home screen accepts from one app.
    val scale = minOf(density, 1100 / width.value)
    val scene = ScenePainter(context, content.design, wide, (width.value * scale).toInt(), (height.value * scale).toInt())
    // A cut-off scene moves the words towards the edge. They keep their distance.
    val left = maxOf((scene.text.left / scale).dp, 20.dp)
    val right = minOf((scene.text.right / scale).dp, width - 16.dp)
    val captioned = !wide && !content.design.centered
    val panel = if (captioned) DpSize(width - 16.dp, height * 0.55f) else null
    val area = when {
        panel != null -> DpSize(panel.width - 16.dp, panel.height - 8.dp)
        // The words of centred designs are wider than a small widget.
        !wide -> DpSize(width - 16.dp, (scene.text.height() / scale).dp)
        else -> DpSize(right - left, (scene.text.height() / scale).dp)
    }
    val words = content.words
    val lines = when {
        words == null -> emptyList()
        captioned || content.design.centered && !wide -> fit(context, area, width / 164.dp, caption(words))
        content.design.centered -> fit(context, area, width / 344.dp, centred(words))
        else -> fit(context, area, width / 344.dp, beside(words, content.design.divider && !content.plain))
    }
    val needed = lines.height(context)
    val caption = if (captioned && words != null) {
        val top = height - 8.dp - needed - 8.dp
        RectF(8 * scale, top.value * scale, (width - 8.dp).value * scale, (height - 8.dp).value * scale) to content.palette.widget
    } else {
        null
    }
    val ink = if (content.plain || captioned) content.palette.onWidget else content.design.ink ?: content.palette.onWidget
    val picture = scene.paint(
        content.figure, content.tint?.widget, content.palette.widget.takeIf { content.plain }, corner(context) * scale / density, caption,
    )

    Box(
        GlanceModifier.fillMaxSize().clickable(actionStartActivity(open)).semantics { contentDescription = content.spoken },
        Alignment.Center,
    ) {
        Box(GlanceModifier.size(width, height).appWidgetBackground()) {
            Image(ImageProvider(picture), null, GlanceModifier.fillMaxSize(), ContentScale.FillBounds)
            val middle = captioned || content.design.centered
            val (x, y) = when {
                captioned -> 16.dp to height - 12.dp - needed
                !wide -> 8.dp to (scene.text.top / scale).dp
                else -> left to (scene.text.top / scale).dp
            }
            Box(GlanceModifier.padding(start = x, top = y)) {
                Column(
                    GlanceModifier.size(area.width, if (captioned) needed + 1.dp else area.height),
                    Alignment.Vertical.CenterVertically,
                    if (middle) Alignment.Horizontal.CenterHorizontally else Alignment.Horizontal.Start,
                ) {
                    lines.forEachIndexed { i, line ->
                        if (i > 0 && !middle) Spacer(GlanceModifier.height(GAP))
                        when (line) {
                            is Line.Divider -> Spacer(GlanceModifier.fillMaxWidth().height(1.dp).background(ink.copy(alpha = 0.35f)))
                            is Line.Words -> Text(
                                line.text, GlanceModifier.fillMaxWidth(),
                                TextStyle(
                                    ColorProvider(ink), line.size.sp, if (line.bold) FontWeight.Bold else FontWeight.Medium,
                                    textAlign = if (middle) TextAlign.Center else TextAlign.Start,
                                ),
                                line.lines,
                            )
                            is Line.Age -> AndroidRemoteViews(
                                ageView(context, line, words!!.sharedAt!!, words.sharedText!!, ink, middle),
                                GlanceModifier.fillMaxWidth().height(line.height(context)),
                            )
                        }
                    }
                }
            }
        }
    }
}

private val GAP = 3.dp
val A_MINUTE: Duration = Duration.ofMinutes(1)

private fun age(words: WidgetContent.Words, size: Float, pill: Boolean = false, after: String? = null) =
    words.sharedAt?.let { Line.Age(size, pill, after) }

/** In the order in which something is left out when large text needs the room. The end outlives name and ornament. */
private fun beside(w: WidgetContent.Words, divider: Boolean): List<List<Line>> {
    val name = Line.Words("${w.name ?: "Moly"} ♡", 13f)
    val what = Line.Words(w.what, 19f, bold = true, lines = 2)
    val until = w.until?.let { Line.Words(it, 13f) }
    return listOf(
        listOfNotNull(name, Line.Divider.takeIf { divider }, what, until, age(w, 12f, pill = true)),
        listOfNotNull(name, what, until, age(w, 12f, pill = true)),
        listOfNotNull(what, until, age(w, 12f)),
    )
}

private fun centred(w: WidgetContent.Words): List<List<Line>> {
    fun lines(what: String) = listOfNotNull(Line.Words(what, 14f, bold = true), age(w, 12f, after = w.until))
    return listOf(lines(if (w.name != null && w.sharedAt != null) "${w.name} · ${w.what}" else w.what), lines(w.what))
}

private fun caption(w: WidgetContent.Words): List<List<Line>> {
    val what = Line.Words(w.what, 13f, bold = true)
    return listOf(
        listOfNotNull(what, (w.until ?: w.name)?.let { Line.Words(it, 11f) }, age(w, 11f)),
        listOfNotNull(what, w.until?.let { Line.Words(it, 11f) }, age(w, 11f)),
        listOfNotNull(what, w.until?.let { Line.Words(it, 11f) } ?: age(w, 11f)),
    )
}

/** The first choice that fits at a comfortable size. Only the last one is made as small as it has to be. */
private fun fit(context: Context, area: DpSize, scale: Float, choices: List<List<Line>>): List<Line> {
    fun List<Line>.times(k: Float) = map {
        when (it) {
            is Line.Words -> Line.Words(it.text, it.size * k, it.bold, it.lines)
            is Line.Age -> Line.Age(it.size * k, it.pill, it.after)
            is Line.Divider -> it
        }
    }
    val base = scale.coerceIn(0.85f, 1.25f)
    fun fits(lines: List<Line>) = lines.height(context) <= area.height && lines.all { it.width(context, area.width) <= area.width }
    for (choice in choices) for (k in listOf(1f, 0.93f, 0.86f)) choice.times(base * k).let { if (fits(it)) return it }
    val last = choices.last()
    return generateSequence(0.8f) { it - 0.05f }.takeWhile { it >= 0.4f }.map { last.times(base * it) }.firstOrNull(::fits)
        ?: last.times(base * 0.4f)
}

private fun Line.paint(context: Context) = Paint(Paint.ANTI_ALIAS_FLAG).apply {
    textSize = px(context, size)
    typeface = if (this@paint is Line.Words && bold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
}

private fun px(context: Context, sp: Float) = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, context.resources.displayMetrics)

/** The widest line. A moment may take two lines but never breaks inside a word. */
private fun Line.width(context: Context, room: Dp): Dp {
    val paint = paint(context)
    fun measure(text: String) = (paint.measureText(text) / context.resources.displayMetrics.density).dp + 1.dp
    return when (this) {
        is Line.Divider -> 0.dp
        is Line.Words -> if (lines == 1) measure(text) else text.split(' ').maxOf(::measure)
        is Line.Age -> measure("12 min ago" + (after?.let { " · $it" } ?: "")) + (if (pill) 34.dp else 16.dp)
    }.let { if (this is Line.Words && lines > 1 && rows(context, room) > lines) room + 1.dp else it }
}

/** How many rows words take when they wrap at spaces. */
private fun Line.Words.rows(context: Context, room: Dp): Int {
    val paint = paint(context)
    val wide = room.value * context.resources.displayMetrics.density
    var rows = 1
    var row = ""
    for (word in text.split(' ')) {
        val longer = if (row.isEmpty()) word else "$row $word"
        if (paint.measureText(longer) <= wide) row = longer else { rows++; row = word }
    }
    return rows
}

private fun Line.height(context: Context): Dp = when (this) {
    is Line.Divider -> 1.dp
    else -> {
        val font = paint(context).fontMetrics
        val row = ceil(font.bottom - font.top) / context.resources.displayMetrics.density
        (row * lines).dp + if (this is Line.Age && pill) 6.dp else 0.dp
    }
}

private fun List<Line>.height(context: Context): Dp {
    var sum = 0.dp
    forEach { sum += it.height(context) }
    val middle = none { it is Line.Words && it.lines > 1 }
    return if (middle) sum else sum + GAP * (size - 1).coerceAtLeast(0)
}

/** As round as everything else on this home screen, in pixels. */
private fun corner(context: Context): Float =
    if (Build.VERSION.SDK_INT >= 31) context.resources.getDimension(android.R.dimen.system_app_widget_background_radius)
    else MolyTokens.radiusPanel.value * context.resources.displayMetrics.density

/**
 * "12m ago" that keeps counting while Moly isn't running, with Android's own DateTimeView in the home screen. It is
 * not part of the public SDK, so every phone proves once that it can show one. Otherwise, and that is just as true,
 * the widget says when the moment was shared. The view itself says "now" and then "12m". The "ago" is added once a
 * minute has passed, see [redrawInTime].
 */
private fun ageView(context: Context, line: Line.Age, at: Instant, sharedText: String, ink: Color, middle: Boolean): RemoteViews {
    val counts = counts ?: works(context).also { counts = it }
    return ageView(context, line, at, sharedText, ink, middle, counts)
}

@Volatile private var counts: Boolean? = null

private fun works(context: Context) = runCatching {
    ageView(context, Line.Age(12f, true, null), Instant.now(), "", Color.Black, false, true).apply(context, FrameLayout(context))
}.isSuccess

private fun ageView(context: Context, line: Line.Age, at: Instant, sharedText: String, ink: Color, middle: Boolean, counts: Boolean) =
    RemoteViews(context.packageName, if (counts) R.layout.widget_age else R.layout.widget_age_plain).apply {
        val color = ink.toArgb()
        val size = px(context, line.size)
        setInt(R.id.age, "setGravity", (if (middle) Gravity.CENTER_HORIZONTAL else Gravity.START) or Gravity.CENTER_VERTICAL)
        // Always everything: the home screen may put this on the view of the previous moment.
        val pill = if (ink.luminance() > 0.5f) R.drawable.age_pill_light else R.drawable.age_pill_dark
        setInt(R.id.age_pill, "setBackgroundResource", if (line.pill) pill else 0)
        val side = if (line.pill) (9 * context.resources.displayMetrics.density).toInt() else 0
        setViewPadding(R.id.age_pill, side, 0, side, 0)
        setInt(R.id.age_clock, "setColorFilter", color)
        setTextColor(R.id.age_time, color)
        setTextViewTextSize(R.id.age_time, TypedValue.COMPLEX_UNIT_PX, size)
        if (counts) {
            setBoolean(R.id.age_time, "setShowRelativeTime", true)
            setLong(R.id.age_time, "setTime", at.toEpochMilli())
        } else {
            setTextViewText(R.id.age_time, sharedText)
        }
        val ago = if (counts && at <= Instant.now().minus(A_MINUTE)) context.getString(R.string.ago) else ""
        setTextViewText(R.id.age_after, ago + (line.after?.let { " · $it" } ?: ""))
        setTextColor(R.id.age_after, color)
        setTextViewTextSize(R.id.age_after, TypedValue.COMPLEX_UNIT_PX, size)
    }
