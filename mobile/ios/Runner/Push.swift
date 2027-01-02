import Flutter
import UIKit
import WidgetKit

/// Quiet pushes: the server says "there is news", and the widget fetches it. They contain nothing about anybody and show
/// nothing, so nobody has to be asked for permission. iOS decides when they arrive, and drops some. For the ones that
/// can be seen there is Notices.
enum Push {
    private static var channel: FlutterMethodChannel?
    /// Apple's addresses of this app and of its widget, as far as they are known. Apple may answer late, or not at all
    /// without a connection, so nobody waits for them: Dart is told when there is something new.
    private static var app: String?
    private static var widget: String?

    static func start(_ application: UIApplication) {
        application.registerForRemoteNotifications()
        #if targetEnvironment(simulator)
        PracticePush.start(application)
        app = PracticePush.address
        #endif
    }

    static func use(_ channel: FlutterMethodChannel) { self.channel = channel }

    static func registered(_ token: Data) {
        #if !targetEnvironment(simulator)
        app = hex(token)
        channel?.invokeMethod("addresses", arguments: nil)
        #endif
    }

    /// For Dart, which passes them on to the server.
    static func addresses() async -> [String: Any]? {
        // From iOS 26 on a widget has its own address and hears the news even if Moly was swiped away.
        if #available(iOS 26, *) {
            Task { @MainActor in
                guard let found = await WidgetCenter.shared.currentPushInfo.map({ hex($0.token) }), found != widget else { return }
                widget = found
                channel?.invokeMethod("addresses", arguments: nil)
            }
        }
        guard let app else { return nil }
        let known: [String: Any] = ["platform": "IOS", "token": app, "alerts": await Notices.wanted()]
        return known.merging(widget.map { ["widgetToken": $0] } ?? [:]) { $1 }
    }

    /// The same phone, but somebody has changed what it wants to hear.
    static func changed() { channel?.invokeMethod("addresses", arguments: nil) }

    /// iOS gives this about 30 seconds.
    static func arrived(open: Bool) async -> UIBackgroundFetchResult {
        if open {
            await MainActor.run { channel?.invokeMethod("news", arguments: nil) } // Dart asks, and shows it to the widget too
            return .newData
        }
        let store = WidgetStore()
        let before = store.snapshot?.revision
        await store.refresh()
        guard store.snapshot?.revision != before else { return .noData }
        WidgetCenter.shared.reloadAllTimelines()
        return .newData
    }

    private static func hex(_ token: Data) -> String { token.map { String(format: "%02x", $0) }.joined() }
}
