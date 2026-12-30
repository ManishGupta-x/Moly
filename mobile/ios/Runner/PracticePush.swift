#if targetEnvironment(simulator)
import UIKit
import UserNotifications

/// Only in a simulator, where the practice server plays Apple's part with `simctl push`. That tool differs from Apple in
/// three ways: it goes by the id of the simulator, it refuses pushes that show nothing, and since iOS 27 it wakes an app
/// without telling it why. So this gives the test pushes a silent place in the Notification Center, notices by itself
/// that Moly was woken, and then does what a real push does.
final class PracticePush: NSObject, UNUserNotificationCenterDelegate {
    static let address = ProcessInfo.processInfo.environment["SIMULATOR_UDID"].map { "simulator-\($0)" }

    private static let shared = PracticePush()
    private var last = Date.now
    private var started = false

    static func start(_ application: UIApplication) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .provisional]) { _, _ in } // asks nobody
        center.delegate = shared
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
            application.endBackgroundTask(task)
        }
    }

    /// Moly is open.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        _ = await Push.arrived(open: true)
        return []
    }
}
#endif
