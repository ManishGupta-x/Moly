import UserNotifications
import WidgetKit

/// iOS starts this for every notification, also after Moly was swiped away, and waits up to 30 seconds for the words.
/// The widget gets the news on the way.
final class NoticeService: UNNotificationServiceExtension {
    private var show: (() -> Void)?

    override func didReceive(_ request: UNNotificationRequest, withContentHandler done: @escaping (UNNotificationContent) -> Void) {
        let content = request.content.mutableCopy() as! UNMutableNotificationContent
        show = { done(content) }
        Task { @MainActor in
            let store = WidgetStore()
            let before = store.snapshot?.revision
            let fresh = await store.refresh()
            if store.snapshot?.revision != before { WidgetCenter.shared.reloadAllTimelines() }
            guard let show else { return } // the time was up
            Notice(store, fresh: fresh).write(into: content)
            self.show = nil
            show()
        }
    }

    /// As it came: that there is something.
    override func serviceExtensionTimeWillExpire() {
        show?()
        show = nil
    }
}
