import Flutter
import WidgetKit

/// The Flutter side of the widget. See lib/core/platform/widget_bridge.dart.
enum WidgetChannel {
    static func register(with messenger: FlutterBinaryMessenger) {
        let store = WidgetStore()
        FlutterMethodChannel(name: "moly/widget", binaryMessenger: messenger).setMethodCallHandler { call, result in
            let arguments = call.arguments as? [String: Any] ?? [:]
            switch call.method {
            case "show":
                store.save(Data((arguments["snapshot"] as? String ?? "").utf8), startedIn: store.epoch)
            case "saveToken":
                store.saveAccess(baseUrl: arguments["baseUrl"] as? String ?? "", token: arguments["token"] as? String ?? "")
            case "clear":
                store.clear(forgetToken: true)
            case "isHidden":
                return result(store.hidden)
            case "setHidden":
                store.hidden = arguments["hidden"] as? Bool ?? false
            case "artDirectory":
                return result(store.artDirectory.path)
            case "place":
                return result(false) // iOS has no way to offer this. The app explains the steps instead.
            default:
                return result(FlutterMethodNotImplemented)
            }
            WidgetCenter.shared.reloadAllTimelines()
            result(nil)
        }
    }
}
