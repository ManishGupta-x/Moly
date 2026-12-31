package app.moly.moly.widget

import android.content.Context
import android.os.Build
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.OutOfQuotaPolicy
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.time.Instant
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject

/** The button on a widget. It works without opening Moly. */
class SendGesture : ActionCallback {
    override suspend fun onAction(context: Context, glanceId: GlanceId, parameters: ActionParameters) {
        val work = OneTimeWorkRequestBuilder<GestureWorker>().setInputData(workDataOf(KIND.name to parameters[KIND]))
        // Older phones start it at once by themselves, and would want a notification for an expedited one.
        if (Build.VERSION.SDK_INT >= 31) work.setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
        // A second tap while the first is on its way does nothing.
        WorkManager.getInstance(context).enqueueUniqueWork("moly-gesture", ExistingWorkPolicy.KEEP, work.build())
    }

    companion object {
        val KIND = ActionParameters.Key<String>("kind")
    }
}

/**
 * Sends a hug, or says hi. What the button says afterwards is what really happened. After a lost answer it asks once more with
 * the same key, so that one tap never becomes two. Same as `send` in WidgetStore.swift.
 */
class GestureWorker(context: Context, parameters: WorkerParameters) : CoroutineWorker(context, parameters) {
    override suspend fun doWork(): Result {
        val store = WidgetStore(applicationContext)
        val epoch = store.epoch
        val kind = inputData.getString(SendGesture.KIND.name) ?: return Result.success()
        val access = store.access() ?: return Result.success()
        val pair = store.snapshot()?.pairId ?: return Result.success()
        fun ask() = access.ask("POST", "/v1/widget/gesture", id.toString(), JSONObject(mapOf("pairId" to pair, "kind" to kind)))
        val answer = withContext(Dispatchers.IO) { ask() ?: ask() }
        val arrived = answer?.first == 200
        if (arrived) store.save(answer.second, epoch)
        store.save(Sent(kind, Instant.now(), arrived), epoch)
        redrawWidgets(applicationContext)
        return Result.success()
    }
}

/** The two things the widget's own key can do: read its snapshot, and send a hug or say hi. Null without an answer. */
internal fun WidgetStore.Access.ask(method: String, path: String, key: String? = null, body: JSONObject? = null): Pair<Int, String>? {
    val http = URL(baseUrl + path).openConnection() as HttpURLConnection
    return try {
        http.requestMethod = method
        http.connectTimeout = 10_000
        http.readTimeout = 10_000
        http.instanceFollowRedirects = false // the token goes to our server only
        http.setRequestProperty("Authorization", "Bearer $token")
        if (key != null) http.setRequestProperty("Idempotency-Key", key)
        if (body != null) {
            http.setRequestProperty("Content-Type", "application/json")
            http.doOutput = true
            http.outputStream.use { it.write(body.toString().toByteArray()) }
        }
        val status = http.responseCode
        status to if (status == 200) http.inputStream.bufferedReader().use { it.readText() } else ""
    } catch (_: IOException) {
        null
    } finally {
        http.disconnect()
    }
}
