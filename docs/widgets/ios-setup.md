# The iPhone app on a Mac

Version 0.1 with its first, simpler widget passed everything below on 2026-12-29, with Xcode 27.0 on a Mac and with 26.6 at GitHub: build, start, welcome screen on a simulated iPhone 17, native tests, release build without signing. **Nobody has seen the app beyond the welcome screen, or the widget, on an iPhone yet.** The rewritten widget of version 0.2 passed the same steps at GitHub on 2026-12-30. The free designs, tinted versions included, were looked at in the pictures its test draws and match Android.

## 1. Build and test, without an Apple account

Install Xcode from the App Store, open it once and let it install the iOS simulator. Then, in Terminal:

```bash
git clone --depth 1 -b 3.50.4 https://github.com/flutter/flutter ~/flutter
export PATH="$HOME/flutter/bin:$PATH"
MOLY_API=https://<your backend> bash mobile/ios/check.sh
```

It builds the app, takes a screenshot in the simulator and runs the native tests, which also draw every widget design into `widgets.png`. Everything ends up in `ios-result/`; send back that folder. `open -a Simulator` shows Moly afterwards, to try by hand. GitHub runs the same script when you start it by hand: Actions, iOS, Run workflow.

## 2. On a real iPhone

Open `mobile/ios/Runner.xcworkspace`, choose a team under *Signing & Capabilities* for Runner, MolyWidget **and** MolyNotice, and run `flutter run --release --dart-define=MOLY_API=https://<your backend>`. iOS refuses plain HTTP.

An Apple ID without the paid programme signs for 7 days. Then use other ids than `app.moly.moly` for the app, the widget and the App Group (also in `Shared/WidgetStore.swift`), so that the real ones stay free for the paid account, and take `aps-environment` out of both `.entitlements` files, because pushes need the paid programme. Don't commit that change.

Then check on a real iPhone:

- [ ] The app builds, signs in and pairs with an Android phone
- [ ] Small, medium and lock-screen widgets show the partner's pose, name and age, and the age keeps counting on each of them while the Home Screen stays open (on the simulator the small one stops)
- [ ] A new widget has the look chosen in the app. *Edit Widget* gives one its own
- [ ] Tinted and clear Home Screens (long press, Edit, Customize) keep it readable
- [ ] A moment ends by itself in flight mode
- [ ] Disconnecting clears the widget
- [ ] The lock-screen widget hides its content when the phone is locked and set to hide sensitive data
- [ ] Tapping opens the partner's postcard
- [ ] How long updates take, noted in [../testing/device-runs.md](../testing/device-runs.md)
