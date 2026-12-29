# Progress

**2026-12-29.** Phases 0 and 1 are done. Phase 2 (technical proof) is met for Android and open for iOS. Nothing is deployed.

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
| 8 | Android ↔ iOS | ❌ | iOS has never been compiled. Needs a Mac |
| 9 | No visible alert | ✅ | The system listed no notification from Moly |
| 10 | Never claims an old update is current | ✅ | Every widget and the offline app show a time |
| 11 | Either person can disconnect | ✅ | Both directions, also offline |
| 12 | A stranger can't read anything | ✅ | Tests with a third account |

The second person was a script using the real API, not a second phone.

## Checks

| Check | Result |
|---|---|
| Backend tests on PostgreSQL 18 | 40 passed |
| App tests, including every screen but three at 200% text | 63 passed |
| `flutter analyze`, format, theme check | clean |
| Android debug and release build | build and start |
| Production setup, run locally with stand-ins for S3 and mail | HTTPS, limits, backup and restore work. Not tried: `deploy.sh` and its way back to the old version |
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

- **iOS:** written, never compiled. The widget target isn't in the Xcode project yet
- **Push:** no Firebase or Apple account, so widgets rely on refreshes every 30 to 60 minutes
- **Real phones:** the app ran on a Motorola Edge 60 Pro (Android 17) for the first time: sign-in, character, Explore. Pairing and the widget haven't been tried on it. Battery savers of some makers are the biggest unknown
- **A disconnection made offline** reaches the server only when Moly is next open with a connection. This phone is cleared at once
- **Data export:** not built. Required before any store release
- **Server:** ready to deploy on AWS Lightsail and tried locally as a whole. Nothing exists on AWS yet (D17)

## Next step

The owner picks a domain and says yes to the server (US$12 a month from the credits). Then follow [docs/deployment](docs/deployment/README.md). Without waiting for that: data export, see Phase 3 in [TASKS.md](TASKS.md).
