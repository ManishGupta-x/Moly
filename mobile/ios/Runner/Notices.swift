import Flutter
import UIKit
import UserNotifications

/// Notifications that can be seen. Nobody gets one without having said yes twice: in Moly, and to the phone.
/// Their words come from NoticeService.
final class Notices: NSObject, UNUserNotificationCenterDelegate {
    private static let shared = Notices()
    private static let center = UNUserNotificationCenter.current()

    /// Moly was closed, and starts because somebody tapped a notification. Dart asks for it before it shows anything. An
    /// address that arrives so early would be lost.
    static var openedMoly = false

    /// Where Flutter itself hears about an address, like the one behind the widget. An app that asks iOS to open its own
    /// address while it is just waking up is sometimes refused.
    private static var pages: FlutterMethodChannel?

    static func use(_ messenger: FlutterBinaryMessenger) {
        pages = FlutterMethodChannel(name: "flutter/navigation", binaryMessenger: messenger, codec: FlutterJSONMethodCodec.sharedInstance())
    }

    static func start() {
        center.delegate = shared
        // Whoever opens Moly sees the news itself.
        NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
            center.removeAllDeliveredNotifications()
        }
    }

    /// `yes`, `no`, or `ask` as long as nobody has answered the phone's own question.
    private static func allowed() async -> String {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized: "yes"
        case .denied: "no"
        default: "ask" // also the silent trial that only a simulator has
        }
    }

    /// Whether the server may send some to this phone.
    static func wanted() async -> Bool {
        guard WidgetStore().notices else { return false }
        return await allowed() == "yes"
    }

    /// For Dart.
    static func state() async -> [String: Any] {
        let store = WidgetStore()
        return ["allowed": await allowed(), "on": store.notices, "detail": store.noticeDetail]
    }

    static func set(on: Bool, detail: Bool) async -> [String: Any] {
        let store = WidgetStore()
        (store.notices, store.noticeDetail) = (on, detail)
        // The phone asks its own question once. After that only its settings can change the answer.
        if on, await allowed() == "ask" { _ = try? await center.requestAuthorization(options: [.alert, .sound]) }
        return await state()
    }

    /// Where the phone keeps its answer.
    @MainActor static func openSettings() {
        var place = UIApplication.openSettingsURLString
        if #available(iOS 16, *) { place = UIApplication.openNotificationSettingsURLString }
        URL(string: place).map { UIApplication.shared.open($0) }
    }

    /// Moly is open, and shows the news itself.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        _ = await Push.arrived(open: true)
        return []
    }

    /// Somebody tapped one. It leads to what it was about.
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler done: @escaping () -> Void) {
        done()
        guard response.actionIdentifier == UNNotificationDefaultActionIdentifier, !Self.openedMoly else { return }
        DispatchQueue.main.async {
            Self.pages?.invokeMethod("pushRouteInformation", arguments: ["location": "moly://app" + Notice.page(WidgetStore()), "state": NSNull()])
        }
    }
}
