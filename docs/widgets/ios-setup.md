# The iPhone app on a Mac

The Swift files and the widget target are in the Xcode project but have **never been compiled**, because Xcode only runs on macOS. Expect small fixes.

## 1. Build and test, without an Apple account

Install Xcode from the App Store, open it once and let it install the iOS simulator. Then, in Terminal:

```bash
git clone --depth 1 -b 3.50.4 https://github.com/flutter/flutter ~/flutter
export PATH="$HOME/flutter/bin:$PATH"
MOLY_API=https://<your backend> bash mobile/ios/check.sh
```

It builds the app, runs the native tests and takes a screenshot in the simulator. Everything ends up in `ios-result/`; send back that folder. `open -a Simulator` shows Moly afterwards, to try by hand. GitHub runs the same script for the branch `ios-build`.

## 2. On a real iPhone

Open `mobile/ios/Runner.xcworkspace`, choose a team under *Signing & Capabilities* for Runner **and** MolyWidget, and run `flutter run --release --dart-define=MOLY_API=https://<your backend>`. iOS refuses plain HTTP.

An Apple ID without the paid programme signs for 7 days. Then use other ids than `app.moly.moly` for the app, the widget and the App Group (also in `Shared/WidgetStore.swift`), so that the real ones stay free for the paid account. Don't commit that change.

Then check on a real iPhone:

- [ ] The app builds, signs in and pairs with an Android phone
- [ ] Small, medium and lock-screen widgets show the partner's pose, name and time
- [ ] A moment ends by itself in flight mode
- [ ] Disconnecting clears the widget
- [ ] The lock-screen widget hides its content when the phone is locked and set to hide sensitive data
- [ ] Tapping opens the partner's postcard
- [ ] How long updates take, noted in [../testing/device-runs.md](../testing/device-runs.md)
