import Flutter
import WidgetKit

/// The Flutter side of the widget. See lib/core/platform/widget_bridge.dart.
enum WidgetChannel {
    static func register(with messenger: FlutterBinaryMessenger) {
        let store = WidgetStore()
        let channel = FlutterMethodChannel(name: "moly/widget", binaryMessenger: messenger)
        Push.use(channel)
        channel.setMethodCallHandler { call, result in
            let arguments = call.arguments as? [String: Any] ?? [:]
            switch call.method {
            case "show":
                store.save(Data((arguments["snapshot"] as? String ?? "").utf8), startedIn: store.epoch)
            case "saveToken":
                store.saveAccess(baseUrl: arguments["baseUrl"] as? String ?? "", token: arguments["token"] as? String ?? "")
            case "clear":
                store.clear(forgetToken: true)
            case "putAway":
                store.putAway = arguments["gesture"] as? String
            case "isHidden":
                return result(store.hidden)
            case "setHidden":
                store.hidden = arguments["hidden"] as? Bool ?? false
            case "artDirectory":
                return result(store.artDirectory.path)
            case "timeZone":
                return result(TimeZone.current.identifier)
            case "addresses":
                return result(Push.addresses())
            case "look":
                let look = store.look
                return result(["design": look.design, "color": look.color, "showName": look.showName, "showDays": look.showDays, "calm": look.calm])
            case "place":
                store.look = WidgetLook(
                    design: arguments["design"] as? String ?? "pink_heart",
                    color: arguments["color"] as? String ?? "signature",
                    showName: arguments["showName"] as? Bool ?? true,
                    showDays: arguments["showDays"] as? Bool ?? true,
                    calm: arguments["calm"] as? Bool ?? false
                )
                WidgetCenter.shared.reloadAllTimelines()
                return result(false) // iOS has no way to offer a widget. The app explains the steps instead.
            case "setDisplay":
                store.save(display: Data((arguments["display"] as? String ?? "").utf8))
            default:
                return result(FlutterMethodNotImplemented)
            }
            WidgetCenter.shared.reloadAllTimelines()
            result(nil)
        }
    }
}
