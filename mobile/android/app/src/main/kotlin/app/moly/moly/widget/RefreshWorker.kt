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
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Best effort: asks the server for the partner's current moment and redraws the widget. Android decides when this
 * runs. Doze, battery saver and some manufacturers delay it, so nothing in the app promises a delivery time.
 */
class RefreshWorker(context: Context, parameters: WorkerParameters) : CoroutineWorker(context, parameters) {

    override suspend fun doWork(): Result {
        val store = WidgetStore(applicationContext)
        val epoch = store.epoch // before the token, so nothing forgotten in between can come back
        val access = store.access()
        if (access != null) withContext(Dispatchers.IO) { fetch(store, access, epoch) }
        redrawWidgets(applicationContext)
        return Result.success()
    }

    private fun fetch(store: WidgetStore, access: WidgetStore.Access, epoch: Int) {
        // Offline the widget keeps its last picture together with its time.
        val (status, answer) = access.ask("GET", "/v1/widget/snapshot") ?: return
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
    }

    companion object {
        private const val PERIODIC = "moly-refresh"
        private const val NOW = "moly-refresh-now"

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
