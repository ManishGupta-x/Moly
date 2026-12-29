# Finishing the iOS widget on a Mac

The Swift files are complete but have **never been compiled**, because Xcode only runs on macOS. Expect small fixes. The widget target is not in the Xcode project yet: adding one by hand-editing `project.pbxproj` on Windows couldn't be tested.

You need a Mac with a current Xcode, an Apple Developer account for App Groups, and an iPhone.

1. Run `flutter pub get` in `mobile/`, then open `mobile/ios/Runner.xcworkspace`.
2. **File ▸ New ▸ Target ▸ Widget Extension**. Name it `MolyWidget`, without Live Activity, control or configuration intent. Delete the files Xcode generates and add the existing ones from `mobile/ios/MolyWidget/`. Set its deployment target to iOS 16.0.
3. Set the extension's Info.plist to `MolyWidget/Info.plist`, and *Code Signing Entitlements* to `MolyWidget/MolyWidget.entitlements`. For Runner use `Runner/Runner.entitlements`.
4. Add `Shared/WidgetStore.swift` to **both** targets and `Runner/WidgetChannel.swift` to Runner.
5. Add `mobile/assets/fonts/Baloo2.ttf` to the MolyWidget target's resources.
6. In *Signing & Capabilities* add the App Group `group.app.moly.moly` to both targets.
7. Move the *Embed Foundation Extensions* build phase above *Thin Binary*. Otherwise Xcode can report a dependency cycle.
8. Run with `flutter run --dart-define=MOLY_API=https://<your backend>`. iOS refuses plain HTTP, and `10.0.2.2` exists only on Android emulators.

Then check on a real iPhone:

- [ ] The app builds, signs in and pairs with an Android phone
- [ ] Small, medium and lock-screen widgets show the partner's pose, name and time
- [ ] A moment ends by itself in flight mode
- [ ] Disconnecting clears the widget
- [ ] The lock-screen widget hides its content when the phone is locked and set to hide sensitive data
- [ ] Tapping opens the partner's postcard
- [ ] How long updates take, noted in [../testing/device-runs.md](../testing/device-runs.md)
