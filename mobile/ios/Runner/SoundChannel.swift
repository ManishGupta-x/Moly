import AudioToolbox
import Flutter

/// Moly's own short sounds. See lib/core/platform/sounds.dart. System sounds mix with music and respect the silent switch.
enum SoundChannel {
    private static var loaded: [String: SystemSoundID] = [:]

    static func register(with messenger: FlutterBinaryMessenger) {
        FlutterMethodChannel(name: "moly/sound", binaryMessenger: messenger).setMethodCallHandler { call, result in
            guard ["load", "play"].contains(call.method), let name = (call.arguments as? [String: Any])?["name"] as? String
            else { return result(FlutterMethodNotImplemented) }
            if let sound = loaded[name] ?? load(name), call.method == "play" { AudioServicesPlaySystemSound(sound) }
            result(nil)
        }
    }

    private static func load(_ name: String) -> SystemSoundID? {
        let key = FlutterDartProject.lookupKey(forAsset: "assets/sounds/\(name).wav")
        guard let file = Bundle.main.url(forResource: key, withExtension: nil) else { return nil }
        var sound: SystemSoundID = 0
        guard AudioServicesCreateSystemSoundID(file as CFURL, &sound) == kAudioServicesNoError else { return nil }
        loaded[name] = sound
        return sound
    }
}
