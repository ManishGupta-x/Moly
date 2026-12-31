package app.moly.moly.widget

import android.content.Context
import android.content.Intent
import android.graphics.RectF
import android.os.Build
import android.util.TypedValue
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.RemoteViews
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.action.actionParametersOf
import androidx.glance.action.clickable
import androidx.glance.appwidget.AndroidRemoteViews
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.ContentScale
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import app.moly.moly.R
import java.time.Duration
import java.time.Instant

/** The whole widget. Cells of a home screen come in many shapes, the card keeps close to the shape it was made for. */
@Composable
fun WidgetCard(content: WidgetContent, cell: DpSize, open: Intent) {
    val context = LocalContext.current.inMolysLanguage()
    val density = context.resources.displayMetrics.density
    val wide = cell.width >= 220.dp && cell.width / cell.height >= 1.05f
    val shape = if (wide) 1.48f..2.6f else 0.72f..1.35f
    val width = minOf(cell.width, cell.height * shape.endInclusive)
    val height = minOf(cell.height, cell.width / shape.start)
    val counts = counts ?: works(context).also { counts = it }

    // A picture as sharp as the screen, within what a home screen accepts from one app.
    val card = CardPainter(context, content, wide, width.value, height.value, counts).paint(minOf(density, 1100 / width.value), corner(context) / density)

    Box(
        GlanceModifier.fillMaxSize().clickable(actionStartActivity(open)).semantics { contentDescription = content.spoken },
        Alignment.Center,
    ) {
        Box(GlanceModifier.size(width, height).appWidgetBackground()) {
            Image(ImageProvider(card.picture), null, GlanceModifier.fillMaxSize(), ContentScale.FillBounds)
            card.age?.let {
                At(it.box) { AndroidRemoteViews(ageView(context, it, content.words.sharedAt!!), GlanceModifier.fillMaxSize()) }
            }
            card.button?.let {
                val label = context.getString(content.label)
                val send = actionRunCallback<SendGesture>(actionParametersOf(SendGesture.KIND to content.kind))
                At(it.box) {
                    Box(GlanceModifier.fillMaxSize().cornerRadius(it.corner.dp).clickable(send).semantics { contentDescription = label }) {}
                }
            }
        }
    }
}

/** Something on top of the picture. */
@Composable
private fun At(box: RectF, content: @Composable () -> Unit) = Box(GlanceModifier.padding(start = box.left.dp, top = box.top.dp)) {
    Box(GlanceModifier.size(box.width().dp, box.height().dp)) { content() }
}

val A_MINUTE: Duration = Duration.ofMinutes(1)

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
private fun ageView(context: Context, age: Painted.Age, at: Instant) = RemoteViews(context.packageName, R.layout.widget_age).apply {
    val color = age.ink.toArgb()
    val density = context.resources.displayMetrics.density
    val size = age.size * density
    setInt(R.id.age, "setGravity", (if (age.middle) Gravity.CENTER_HORIZONTAL else Gravity.START) or Gravity.CENTER_VERTICAL)
    // Always everything: the home screen may put this on the view of the previous moment.
    val pill = if (age.ink.luminance() > 0.5f) R.drawable.age_pill_light else R.drawable.age_pill_dark
    setInt(R.id.age_pill, "setBackgroundResource", if (age.pill) pill else 0)
    val side = if (age.pill) (9 * density).toInt() else 0
    setViewPadding(R.id.age_pill, side, 0, side, 0)
    setTextColor(R.id.age_time, color)
    setTextViewTextSize(R.id.age_time, TypedValue.COMPLEX_UNIT_PX, size)
    setBoolean(R.id.age_time, "setShowRelativeTime", true)
    setLong(R.id.age_time, "setTime", at.toEpochMilli())
    val ago = if (at <= Instant.now().minus(A_MINUTE)) context.getString(R.string.ago) else ""
    setTextViewText(R.id.age_after, ago + (age.after?.let { " · $it" } ?: ""))
    setTextColor(R.id.age_after, color)
    setTextViewTextSize(R.id.age_after, TypedValue.COMPLEX_UNIT_PX, size)
}

@Volatile private var counts: Boolean? = null

private fun works(context: Context) = runCatching {
    ageView(context, Painted.Age(RectF(), 12f, Color.Black, pill = true, middle = false, after = null), Instant.now()).apply(context, FrameLayout(context))
}.isSuccess
