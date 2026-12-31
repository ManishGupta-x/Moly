package app.moly.moly.widget

import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class SnapshotTest {
    private val now = Instant.parse("2026-12-31T12:00:00Z")
    private fun ago(minutes: Long) = now.minusSeconds(minutes * 60)
    private fun status(kind: String, minutes: Long, lasts: Long) = Snapshot.Status(kind, ago(minutes), ago(minutes).plusSeconds(lasts * 60))
    private fun snapshot(status: Snapshot.Status?, reaction: Snapshot.Status?, ahead: Long = 0, saved: Instant = now) =
        Snapshot("pair", 1, "Robin", "look", status, saved, Duration.ofMinutes(ahead), null, reaction, canSend = true)

    /** The same days as in looks_test.dart. */
    @Test fun countsYearsAndTheDaysSinceTheLastAnniversary() {
        fun together(since: String, today: String) = Together.since(LocalDate.parse(since), LocalDate.parse(today))
        assertEquals(Together(0, 268), together("2026-04-05", "2026-12-29"))
        assertEquals(Together(1, 0), together("2025-12-29", "2026-12-29"))
        assertEquals(Together(1, 364), together("2024-12-30", "2026-12-29"))
        assertEquals(Together(0, 0), together("2026-12-30", "2026-12-29")) // already tomorrow where the partner is
        assertEquals(Together(1, 364), together("2024-02-29", "2026-02-28"))
        assertEquals(Together(2, 0), together("2024-02-29", "2026-03-01"))
        assertEquals(Together(4, 0), together("2024-02-29", "2028-02-29"))
    }

    @Test fun aGestureIsShownForAnHourUnlessAMomentCameAfterIt() {
        assertEquals("HUG", snapshot(status("BUSY", 30, 60), status("HUG", 5, 600)).gestureAt(now)?.kind)
        assertNull(snapshot(status("BUSY", 5, 60), status("HUG", 30, 600)).gestureAt(now))
        assertNull(snapshot(null, status("HUG", 60, 600)).gestureAt(now))
        assertNull(snapshot(null, status("DANCE", 5, 600)).gestureAt(now)) // from a newer Moly
        // A moment that has ended doesn't hide what came before it.
        assertEquals("HI", snapshot(status("BUSY", 5, 4), status("HI", 30, 600)).gestureAt(now)?.kind)
    }

    @Test fun aSignIsAnEmojiOrTheNameOfADrawing() {
        for (emoji in listOf("🍳", "❤️", "🇮🇳", "👩‍❤️‍👨", "✨")) assertEquals(true, WidgetContent.isEmoji(emoji))
        for (name in listOf(null, "", "eating", "newdrawing")) assertEquals(false, WidgetContent.isEmoji(name))
        assertEquals("EATING", WidgetContent.borrowed("eating"))
        assertEquals("GAMING", WidgetContent.borrowed("gaming"))
        for (sign in listOf(null, "", "🍳", "newdrawing", "none")) assertNull(WidgetContent.borrowed(sign))
    }

    @Test fun askingAgainIsNoNewsByItself() {
        val before = snapshot(status("BUSY", 5, 60), null)
        assertEquals(true, RefreshWorker.sameNews(before, before.copy(savedAt = now.plusSeconds(120), serverAhead = Duration.ofSeconds(3))))
        assertEquals(false, RefreshWorker.sameNews(before, before.copy(status = status("AWAKE", 0, 60))))
        assertEquals(false, RefreshWorker.sameNews(before, before.copy(canSend = false)))
        assertEquals(false, RefreshWorker.sameNews(before, null))
        assertEquals(true, RefreshWorker.sameNews(null, null))
    }

    @Test fun timesAreOnThisPhonesClock() {
        val ahead = snapshot(status("BUSY", 0, 60), null, ahead = 10)
        assertEquals(ago(10), ahead.statusAt(now)?.createdAt)
        assertEquals(now.plusSeconds(50 * 60), ahead.statusAt(now)?.expiresAt)
        // Never from the future, or an age would run backwards.
        assertEquals(ago(3), snapshot(status("BUSY", 0, 60), null, saved = ago(3)).statusAt(now)?.createdAt)
    }

    @Test fun theButtonSaysForAWhileWhatHappened() {
        assertEquals(now.plusSeconds(600), Sent("HUG", now, arrived = true).end)
        assertEquals(now.plusSeconds(60), Sent("HUG", now, arrived = false).end)
    }
}
