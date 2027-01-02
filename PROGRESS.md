# Progress

**2026-12-29.** Phases 0 and 1 are done. Phase 2 (technical proof) is met for Android and open for iOS. A private test server runs on AWS, with version 0.1.

**Version 0.2, the expansion** (moments with timers, looks, widget designs, plans) is built and runs on the development computer. It is on no server and in no store. What is still open is listed in [TASKS.md](TASKS.md), what was seen on a phone in [device-runs.md](docs/testing/device-runs.md).

## The twelve prototype criteria (spec §18)

| # | Criterion | State | How it was checked |
|---|---|---|---|
| 1 | Two people can create accounts | ✅ | In the app, and through the API for the second person |
| 2 | They pair with a code | ✅ | Both directions: code created in the app, and code typed into the app |
| 3 | Each creates a character | ✅ | App |
| 4 | A sets "Missing you" | ✅ | App and API |
| 5 | B reads A's status from the backend | ✅ | App, 40 backend tests |
| 6 | B's widget shows the pose after a refresh | ✅ Android | Emulator, app process killed, background job forced |
| 7 | The same in reverse | ✅ | App shares, second person reads it through the API |
| 8 | Android ↔ iOS | ❌ | iOS compiles, but hasn't run on an iPhone |
| 9 | No visible alert | ✅ | The system listed no notification from Moly |
| 10 | Never claims an old update is current | ✅ | Every widget and the offline app show a time |
| 11 | Either person can disconnect | ✅ | Both directions, also offline |
| 12 | A stranger can't read anything | ✅ | Tests with a third account |

The second person was a script using the real API, not a second phone.

## Checks

| Check | Result |
|---|---|
| Backend tests on PostgreSQL 18 | 56 passed |
| App tests, including every screen but three at 200% text | 259 passed |
| Android widget tests | 7 passed |
| iPhone, version 0.1: build, start, native tests | passed on two Macs |
| iPhone, version 0.2 with the new widget: the same steps | passed at GitHub, 2026-12-30 |
| `flutter analyze`, format, theme check | clean |
| Android debug and release build | build and start |
| Production setup, run locally with stand-ins for S3 and mail | HTTPS, limits, backup and restore work |
| Production server | HTTPS, closed ports, restart. See [docs/deployment](docs/deployment/README.md#what-has-been-tried) |
| Device runs | [docs/testing/device-runs.md](docs/testing/device-runs.md) |

Screens without an automated check: entering the sign-in code, waiting for the partner, confirming the pairing. They were used by hand.

## Found and fixed while testing

- Tapping the widget opened home instead of the postcard when Android had stopped the app
- An ended moment stayed on the widget, because Android holds back single background jobs (D16)
- After disconnecting offline with the app closed, the widget could fetch the ex-partner again
- An unfinished disconnection was lost when logging out, and could block a new pairing
- A short server problem during a session renewal would have signed people out
- After creating the first character the app stayed on that screen
- With large text the widget cut off the time

## Not done or not known

- **iOS:** version 0.1 passed on a simulated iPhone. The new widget compiles and passes its tests there. Nothing was seen on a real iPhone yet, see [docs/widgets/ios-setup.md](docs/widgets/ios-setup.md)
- **Push:** built for both (D57, D58, D61). iPhones get them since the server has Apple's key. Android's were tried through Google's real servers with an emulator, and wait for Google's key on the server. How long news takes on real phones hasn't been measured
- **Real phones:** the app ran on a Motorola Edge 60 Pro (Android 17) for the first time: sign-in, character, Explore. Pairing and the widget haven't been tried on it. Battery savers of some makers are the biggest unknown
- **A disconnection made offline** reaches the server only when Moly is next open with a connection. This phone is cleared at once
- **Buying:** only a sandbox shop exists (D22). Prices, store products and the receipt check with Google and Apple are missing
- **Data export:** not built. Required before any store release
- **Server:** runs on AWS Lightsail as a private test (D17). The Gmail login works, a backup reached S3 and opens with the key. No code has reached a real mailbox yet

## Next step

Sign-in, pairing and the widget on the real phone. iOS: [docs/widgets/ios-setup.md](docs/widgets/ios-setup.md) on a Mac. Without waiting for that: data export, see Phase 3 in [TASKS.md](TASKS.md).
