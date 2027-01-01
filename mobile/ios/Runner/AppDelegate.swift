import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    Notices.start()
    Push.start(application)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken token: Data) {
    Push.registered(token)
  }

  override func application(
    _ application: UIApplication, didReceiveRemoteNotification message: [AnyHashable: Any],
    fetchCompletionHandler done: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    let open = application.applicationState == .active
    Task { done(await Push.arrived(open: open)) }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    WidgetChannel.register(with: engineBridge.applicationRegistrar.messenger())
    SoundChannel.register(with: engineBridge.applicationRegistrar.messenger())
  }
}
