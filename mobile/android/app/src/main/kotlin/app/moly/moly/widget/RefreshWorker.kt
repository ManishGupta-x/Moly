package app.moly.moly.widget

import android.content.Context
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import java.time.Duration
import java.time.Instant
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Best effort: asks the server for the partner's current moment and redraws the widget. Android decides when this
 * runs. Doze, battery saver and some manufacturers delay it, so nothing in the app promises a delivery time. While the
 * phone is in use an alarm asks much more often, see [redrawInTime]. This one is the net below it.
 */
class RefreshWorker(context: Context, parameters: WorkerParameters) : CoroutineWorker(context, parameters) {

    override suspend fun doWork(): Result {
        fetchNews(applicationContext)
        redrawWidgets(applicationContext)
        return Result.success()
    }

    companion object {
        private const val PERIODIC = "moly-refresh"
        private const val NOW = "moly-refresh-now"

        /** Whether the server has answered just now, and whether a widget has something else to show since. */
        class News(val fresh: Boolean, val changed: Boolean)

        suspend fun fetchNews(context: Context): News = withContext(Dispatchers.IO) {
            val store = WidgetStore(context)
            val epoch = store.epoch // before the token, so nothing forgotten in between can come back
            val access = store.access() ?: return@withContext News(fresh = false, changed = false)
            val before = store.snapshot()
            val fresh = fetch(store, access, epoch)
            News(fresh, !sameNews(before, store.snapshot()))
        }

        /** Everything but when it was asked. */
        fun sameNews(before: Snapshot?, now: Snapshot?): Boolean =
            before?.copy(savedAt = Instant.EPOCH, serverAhead = Duration.ZERO) == now?.copy(savedAt = Instant.EPOCH, serverAhead = Duration.ZERO)

        private fun fetch(store: WidgetStore, access: WidgetStore.Access, epoch: Int): Boolean {
            // Offline the widget keeps its last picture together with its time.
            val (status, answer) = access.ask("GET", "/v1/widget/snapshot") ?: return false
            when (status) {
                200 -> store.save(answer, epoch)
                // No longer paired. The partner disappears from this phone.
                404 -> if (store.epoch == epoch) store.clear(forgetToken = false)
                // Signed out, or Moly has just started: it renews this token each time, and the old one ends at
                // once. So the new one gets time to arrive, or the widget would wipe itself.
                401 -> {
                    if (store.access()?.token == access.token) Thread.sleep(5_000)
                    if (store.access()?.token == access.token) store.clear(forgetToken = true)
                }
            }
            return status == 200
        }

        /** After Moly has shown something new. Only the server's answer to the widget itself says whether its button works. */
        fun soon(context: Context) {
            if (placedWidgets(context).isEmpty()) return
            WorkManager.getInstance(context).enqueueUniqueWork(
                NOW,
                ExistingWorkPolicy.REPLACE,
                OneTimeWorkRequestBuilder<RefreshWorker>()
                    .setConstraints(Constraints(requiredNetworkType = NetworkType.CONNECTED))
                    .build(),
            )
        }

        /** Refreshes about every half hour while at least one widget is placed, and not at all otherwise. */
        fun schedule(context: Context) {
            val work = WorkManager.getInstance(context)
            if (placedWidgets(context).isEmpty()) {
                work.cancelUniqueWork(PERIODIC)
                return
            }
            work.enqueueUniquePeriodicWork(
                PERIODIC,
                ExistingPeriodicWorkPolicy.KEEP,
                PeriodicWorkRequestBuilder<RefreshWorker>(Duration.ofMinutes(30))
                    .setConstraints(Constraints(requiredNetworkType = NetworkType.CONNECTED))
                    .build(),
            )
        }
    }
}
