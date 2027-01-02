package app.moly.moly.push

import app.moly.moly.widget.RefreshWorker
import app.moly.moly.widget.WidgetStore
import app.moly.moly.widget.redrawWidgets
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import java.time.Duration
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeoutOrNull

/**
 * Google starts this when the server says "there is news", also after Moly was swiped away. It says nothing else, so the
 * phone fetches the rest itself. Phones that were stopped in the settings, and some makers' battery savers, don't get here.
 */
class PushService : FirebaseMessagingService() {
    override fun onRegistered(installationId: String) = Push.registered(installationId)

    override fun onMessageReceived(message: RemoteMessage) {
        val store = WidgetStore(this)
        if (!store.signedIn) return // a late one, after somebody has logged out
        store.heardNews()
        if (Push.open) return Push.news() // Dart asks, and shows it to the widgets too
        val fetching = scope.async { RefreshWorker.fetchNews(applicationContext) }
        runBlocking {
            // Android gives this a few seconds. Without an answer by then the notification says only that there is something.
            val news = withTimeoutOrNull(PATIENCE.toMillis()) { fetching.await() }
            if ("notice" in message.data) Notices.show(applicationContext, Notice.load(applicationContext, fresh = news?.fresh == true))
            if (news == null) RefreshWorker.soon(applicationContext) else if (news.changed) redrawWidgets(applicationContext)
        }
    }

    private companion object {
        val PATIENCE: Duration = Duration.ofSeconds(6)
        val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    }
}
