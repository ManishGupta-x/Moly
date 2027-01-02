package app.moly.moly.push

import app.moly.moly.widget.Snapshot
import java.time.Duration
import java.time.Instant
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** The same cases as on the iPhone, see RunnerTests. */
class NoticeTest {
    private val now = Instant.parse("2027-01-02T12:00:00Z")
    private fun status(kind: String, minutesAgo: Long, lasts: Long = 60) =
        now.minusSeconds(minutesAgo * 60).let { Snapshot.Status(kind, it, it.plusSeconds(lasts * 60)) }

    /** [ahead] is how many minutes the server's clock is ahead of the phone's. */
    private fun newest(status: Snapshot.Status?, reaction: Snapshot.Status?, ahead: Long = 0) =
        Notice.newest(Snapshot("pair", 1, "Robin", "look", status, now.minusSeconds(ahead * 60), Duration.ofMinutes(ahead), null, reaction, true))

    @Test fun itIsAboutTheLastThingThatWasMeantForThisPerson() {
        assertEquals("HUG", newest(status("LOVE_YOU", 5), status("HUG", 1))?.kind)
        assertEquals("LOVE_YOU", newest(status("LOVE_YOU", 1), status("HUG", 5))?.kind)
        assertEquals("HUG", newest(status("BUSY", 1), status("HUG", 5))?.kind)
        assertEquals(true, newest(null, status("HUG", 5))?.gesture)
        assertEquals("missing_you", newest(status("THINKING_OF_YOU", 1), null)?.pose)
    }

    @Test fun whatIsOverOrOnlyAboutTheDayIsNotNamed() {
        assertNull(newest(status("BUSY", 1), null))
        assertNull(newest(status("LOVE_YOU", 61), null))
        assertNull(newest(null, status("HUG", 90)))
        assertNull(newest(null, status("DANCE", 1))) // from a newer Moly
        assertNull(newest(null, null))
    }

    @Test fun aWrongClockOnThePhoneChangesNothing() {
        assertEquals("HUG", newest(null, status("HUG", 1), ahead = 600)?.kind)
        assertEquals("HUG", newest(null, status("HUG", 1), ahead = -600)?.kind)
        assertNull(newest(null, status("HUG", 61), ahead = 600))
    }
}
