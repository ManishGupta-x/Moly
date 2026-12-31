package app.moly.moly.widget

import java.time.Instant
import java.time.LocalTime
import java.time.ZonedDateTime
import org.json.JSONObject

/** How one widget looks. Kept per widget, so two next to each other may differ. Same fields as WidgetLook in Dart. */
data class WidgetLook(
    val design: String,
    val color: String = "signature",
    val showName: Boolean = true,
    /** How long the two have been together, on a wide widget. */
    val showDays: Boolean = true,
    val calm: Boolean = false,
) {

    fun toMap() = mapOf("design" to design, "color" to color, "showName" to showName, "showDays" to showDays, "calm" to calm)

    companion object {
        val DEFAULT = WidgetLook("pink_heart")

        /** The closest to what every widget looked like before there was a choice. */
        val BEFORE = WidgetLook("postcard")

        fun of(read: (String) -> Any?) = WidgetLook(
            read("design") as? String ?: DEFAULT.design,
            read("color") as? String ?: DEFAULT.color,
            read("showName") as? Boolean ?: true,
            read("showDays") as? Boolean ?: true,
            read("calm") as? Boolean ?: false,
        )
    }
}

/** The app's colours on this phone, for widgets that follow them, and up to which plan things may be drawn. */
data class Display(
    val always: Colors, val timetable: List<Colors>, val level: Int, val until: Instant?,
    /** Chosen in Moly, like `hi`. Null follows the phone. */
    val language: String? = null,
) {

    /** @param minute of the day from which these colours hold */
    data class Colors(val minute: Int, val light: String, val dark: String, val mode: String) {
        fun palette(night: Boolean) = if (mode == "dark" || mode == "system" && night) dark else light
    }

    fun levelAt(now: Instant) = if (until != null && !until.isAfter(now)) 0 else level

    /** The last entry before now. Early in the morning that is yesterday's last one. */
    fun colorsAt(time: LocalTime): Colors {
        val minute = time.hour * 60 + time.minute
        return timetable.lastOrNull { it.minute <= minute } ?: timetable.lastOrNull() ?: always
    }

    /** When something about the colours changes by itself. */
    fun nextChange(now: ZonedDateTime): Instant? {
        val switches = timetable.map {
            val today = now.toLocalDate().atTime(it.minute / 60, it.minute % 60).atZone(now.zone)
            (if (today.isAfter(now)) today else today.plusDays(1)).toInstant()
        }
        return (switches + listOfNotNull(until?.takeIf { it.isAfter(now.toInstant()) })).minOrNull()
    }

    companion object {
        val DEFAULT = Display(Colors(0, "blush", "midnight", "light"), emptyList(), 0, null)

        fun parse(json: String): Display {
            val root = JSONObject(json)
            fun colors(o: JSONObject) = Colors(o.optInt("minute"), o.getString("light"), o.getString("dark"), o.getString("mode"))
            val timetable = root.optJSONArray("schedule")
            return Display(
                colors(root),
                List(timetable?.length() ?: 0) { colors(timetable!!.getJSONObject(it)) }.sortedBy(Colors::minute),
                root.optInt("level"),
                if (root.isNull("until")) null else Instant.ofEpochMilli(root.getLong("until")),
                if (root.isNull("language")) null else root.getString("language"),
            )
        }
    }
}
