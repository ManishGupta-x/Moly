package app.moly.moly.push

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import app.moly.moly.R
import app.moly.moly.widget.Snapshot
import app.moly.moly.widget.WidgetStore
import app.moly.moly.widget.inMolysLanguage
import java.io.File
import java.time.Instant

/**
 * The words of a notification. The server and Google only know that there is something: this phone finds out what, and
 * says so only if its owner wants that. The same as Notice.swift.
 */
class Notice(
    /** The partner's nickname, or null for "Moly". */
    val title: String?,
    val body: String,
    /** The partner, as they feel. */
    val picture: Bitmap?,
    /** The page that shows what it is about: the partner with their moment, or Home with the hug. */
    val page: String,
) {
    /** What somebody was notified of, and the pose that goes with it. */
    data class News(val kind: String, val pose: String, val at: Instant, val gesture: Boolean)

    companion object {
        /**
         * What is meant for the partner and not only about the day. Same as CLOSE and InteractionKind on the server, and as the
         * widget's poses and words.
         */
        private val moments = mapOf(
            "MISSING_YOU" to ("missing_you" to R.string.say_missing_you), "NEED_HUG" to ("need_hug" to R.string.say_need_hug),
            "THINKING_OF_YOU" to ("missing_you" to R.string.status_thinking_of_you), "LOVE_YOU" to ("heart_hug" to R.string.say_love_you),
            "FREE_FOR_CALL" to ("free_for_call" to R.string.say_free_for_call), "UNWELL" to ("need_hug" to R.string.status_unwell),
        )
        private val gestures = mapOf(
            "HUG" to ("heart_hug" to R.string.say_hug), "KISS" to ("heart_hug" to R.string.say_kiss),
            "MISS_YOU_TOO" to ("heart_hug" to R.string.say_miss_you_too), "HI" to ("awake" to R.string.say_hi),
            "FREE_NOW" to ("awake" to R.string.say_free_now), "BUSY_NOW" to ("busy" to R.string.status_busy),
        )

        /** The last thing that was worth a notification and still holds. All times are the server's, and so is the clock. */
        fun newest(snapshot: Snapshot): News? {
            val now = snapshot.savedAt.plus(snapshot.serverAhead)
            fun news(from: Snapshot.Status?, known: Map<String, Pair<String, Int>>, gesture: Boolean) =
                from?.takeIf { it.expiresAt > now }?.let { s -> known[s.kind]?.let { News(s.kind, it.first, s.createdAt, gesture) } }
            return listOfNotNull(news(snapshot.status, moments, false), news(snapshot.reaction, gestures, true)).maxByOrNull { it.at }
        }

        /** Names nobody and nothing. It is what everybody gets who didn't ask for more, and whoever has no connection. */
        fun plain(context: Context, page: String = "/home") =
            Notice(null, context.inMolysLanguage().getString(R.string.notice_news), null, page)

        /** [fresh] says that the snapshot has just come from the server. An old one could tell of an old hug. */
        fun load(phone: Context, fresh: Boolean): Notice {
            val context = phone.inMolysLanguage()
            val store = WidgetStore(context)
            val snapshot = store.snapshot()?.takeIf { fresh } ?: return plain(context)
            val news = newest(snapshot) ?: return plain(context)
            val page = if (news.gesture) "/home" else "/home/partner"
            if (!store.noticeDetail || store.hidden) return plain(context, page)
            val words = (if (news.gesture) gestures else moments).getValue(news.kind).second
            val drawn = File(store.artDirectory, "${snapshot.lookKey}/${news.pose}.png")
            return Notice(snapshot.name, context.getString(words), BitmapFactory.decodeFile(drawn.path)?.let(::portrait), page)
        }

        /** Head and shoulders on soft pink: next to the words there is only room for a small square. */
        private fun portrait(partner: Bitmap): Bitmap {
            val tile = Bitmap.createBitmap(240, 240, Bitmap.Config.ARGB_8888)
            Canvas(tile).run {
                drawColor(0xFFFFC5DE.toInt())
                drawBitmap(partner, null, RectF(-52f, 4f, 292f, 348f), Paint(Paint.FILTER_BITMAP_FLAG))
            }
            return tile
        }
    }
}
