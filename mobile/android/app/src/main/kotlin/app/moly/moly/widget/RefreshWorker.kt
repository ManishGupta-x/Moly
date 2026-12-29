package app.moly.moly.widget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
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
        try {
            val http = URL("${access.baseUrl}/v1/widget/snapshot").openConnection() as HttpURLConnection
            http.connectTimeout = 10_000
            http.readTimeout = 10_000
            http.instanceFollowRedirects = false // the token goes to our server only
            http.setRequestProperty("Authorization", "Bearer ${access.token}")
            try {
                when (http.responseCode) {
                    200 -> store.save(http.inputStream.bufferedReader().use { it.readText() }, epoch)
                    // No longer paired. The partner disappears from this phone.
                    404 -> if (store.epoch == epoch) store.clear(forgetToken = false)
                    // Signed out, unless the app has just replaced the token.
                    401 -> if (store.access()?.token == access.token) store.clear(forgetToken = true)
                }
            } finally {
                http.disconnect()
            }
        } catch (_: IOException) {
            // Offline. The widget keeps its last picture together with its time.
        }
    }

    companion object {
        private const val PERIODIC = "moly-refresh"

        /** Refreshes about every half hour while at least one widget is placed, and not at all otherwise. */
        fun schedule(context: Context) {
            val work = WorkManager.getInstance(context)
            val widgets = AppWidgetManager.getInstance(context)
            val placed = listOf(SmallWidgetReceiver::class.java, MediumWidgetReceiver::class.java)
                .any { widgets.getAppWidgetIds(ComponentName(context, it)).isNotEmpty() }
            if (!placed) {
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
