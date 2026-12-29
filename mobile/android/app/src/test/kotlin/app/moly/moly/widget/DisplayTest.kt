package app.moly.moly.widget

import app.moly.moly.widget.Display.Colors
import java.time.Instant
import java.time.LocalTime
import java.time.ZonedDateTime
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class DisplayTest {
    private val always = Colors(0, "blush", "midnight", "system")
    private val morning = Colors(7 * 60, "sage", "midnight", "light")
    private val evening = Colors(21 * 60, "blush", "starglow", "dark")
    private val now = ZonedDateTime.parse("2026-12-29T22:30:00+05:30")

    @Test fun darkOnlyWhenChosenOrFollowed() {
        assertEquals("blush", always.palette(night = false))
        assertEquals("midnight", always.palette(night = true))
        assertEquals("sage", morning.palette(night = true))
        assertEquals("starglow", evening.palette(night = false))
    }

    @Test fun theTimetableGoesRoundTheClock() {
        val display = Display(always, listOf(morning, evening), 2, null)
        assertEquals(evening, display.colorsAt(LocalTime.of(3, 0)))
        assertEquals(morning, display.colorsAt(LocalTime.of(7, 0)))
        assertEquals(evening, display.colorsAt(LocalTime.of(23, 59)))
        assertEquals(always, display.copy(timetable = emptyList()).colorsAt(LocalTime.NOON))
        assertEquals(ZonedDateTime.parse("2026-12-30T07:00:00+05:30").toInstant(), display.nextChange(now))
    }

    @Test fun aPlanThatEndedUnlocksNothing() {
        val end: Instant = now.toInstant().plusSeconds(60)
        val display = Display(always, emptyList(), 2, end)
        assertEquals(2, display.levelAt(now.toInstant()))
        assertEquals(0, display.levelAt(end))
        assertEquals(end, display.nextChange(now))
        assertNull(display.nextChange(now.plusMinutes(1)))
    }
}
