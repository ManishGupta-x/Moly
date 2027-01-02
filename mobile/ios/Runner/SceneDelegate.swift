import Flutter
import UIKit
import UserNotifications

class SceneDelegate: FlutterSceneDelegate {
    override func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        Notices.openedMoly = options.notificationResponse?.actionIdentifier == UNNotificationDefaultActionIdentifier
        super.scene(scene, willConnectTo: session, options: options)
    }
}
