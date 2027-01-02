#if targetEnvironment(simulator)
import UIKit
import UserNotifications

/// Only in a simulator, where the practice server plays Apple's part with `simctl push`. That tool differs from Apple in
/// three ways: it goes by the id of the simulator, it refuses pushes that show nothing, and since iOS 27 it wakes an app
/// without telling it why. So this gives the test pushes a silent place in the Notification Center, notices by itself
/// that Moly was woken, and then does what a real push does.
final class PracticePush {
    static let address = ProcessInfo.processInfo.environment["SIMULATOR_UDID"].map { "simulator-\($0)" }

    private static let shared = PracticePush()
    private var last = Date.now
    private var started = false

    static func start(_ application: UIApplication) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else { return } // somebody has answered for real
            center.requestAuthorization(options: [.alert, .provisional]) { _, _ in } // asks nobody
        }
        // An app that sleeps doesn't count. A gap in the background means that something has just woken it.
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in shared.tick(application) }
    }

    private func tick(_ application: UIApplication) {
        let woken = Date.now.timeIntervalSince(last) > 3 || !started
        last = .now
        started = true
        guard woken, application.applicationState == .background else { return }
        let task = application.beginBackgroundTask()
        Task { @MainActor in
            _ = await Push.arrived(open: false)
            await Self.notify()
            application.endBackgroundTask(task)
        }
    }

    /// `simctl push` never starts NoticeService either. So what should be seen comes silently, and the woken app shows in
    /// its place what NoticeService would have written.
    private static func notify() async {
        let center = UNUserNotificationCenter.current()
        let waiting = await center.deliveredNotifications().filter { $0.request.content.userInfo["notice"] != nil }
        guard !waiting.isEmpty else { return }
        center.removeDeliveredNotifications(withIdentifiers: waiting.map(\.request.identifier))
        let content = UNMutableNotificationContent()
        content.sound = .default
        Notice(WidgetStore(), fresh: true).write(into: content)
        try? await center.add(UNNotificationRequest(identifier: "news", content: content, trigger: nil))
    }
}
#endif
