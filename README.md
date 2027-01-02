![Moly. A little closer, even apart. Two characters share a pink scarf in a sunlit room.](docs/readme/moly.webp)

# Moly

**A home screen widget for two, on Android and iPhone.** Juno taps **Miss you**. When your widget refreshes, you see Juno holding a heart and saying “I miss you.” Tap **Send a hug** on the wide widget to reply while keeping your own **Studying** moment in place.

[Web demo](#web-demo) · [Try the app](#try-the-app) · [Pair locally](#pair-locally) · [Hearts and Shop](#hearts-and-shop) · [Architecture](#architecture) · [Code map](#code-map) · [Run checks](#run-checks)

![Home with two characters and moment shortcuts, the wide widget with a Send a hug button, and the theme picker.](docs/readme/together.webp)

*Home, Widgets and Personalize, captured on an iPhone 18 Pro Max simulator with sample data and Hearts enabled. The default build hides the balance and Shop tab.*

## What you can share

- **A moment** tells your partner what’s happening now. Pick one of 19 presets or write your own with an icon. Each person has one active moment. Change the end time, extend it or clear it early.
- **A gesture** is a short reply, like a hug or a kiss. It leaves both people’s moments in place. The wide widget offers **Say hi** when there’s no moment to answer.
- **A look** brings your character to your partner’s screen. Your room, postcard and widget preferences stay on your phone. The [catalog](contracts/catalog.json) includes 12 themes and 10 widget designs across plans. Save looks or schedule them by time of day.
- **An anniversary** lets you see your time together. The wide widget can display it. The small widget keeps the focus on your partner and one speech bubble.

See how the widgets fit on an [iPhone Home Screen](mobile/assets/images/guide_ios_his.webp) or an [Android home screen](mobile/assets/images/guide_android_home.webp).

**What stays private.** You choose what to share. Moly has no chat history, location tracking or last-seen indicator. Anyone looking at your home screen may see the widget. **Hide on this phone** masks it locally. **Pause sharing** withdraws your current moment. **Disconnect** ends the pairing.

## Web demo

![Moly’s website with a notched iPhone preview and controls for the streak, Shop, skins, achievements and Hearts.](docs/readme/web-demo.webp)

Try Moly in an interactive iPhone-style preview. Reply to Juno, collect sample Hearts and try on an avatar. The demo runs in the browser and resets on reload. Open `site/public/index.html` locally. The [site guide](site/README.md) covers GitLab Pages, GitHub Pages and the legal page placeholders.

## Try the app

Use Flutter **3.50.4**, the version in the [iOS workflow](.github/workflows/ios.yml). The [app manifest](mobile/pubspec.yaml) requires Dart `^3.14.4`. Start an Android emulator. For iOS, use a Mac with Xcode and an iPhone simulator.

```bash
git clone https://github.com/ManishGupta-x/Moly.git
cd Moly
(cd mobile && flutter pub get && flutter run)
```

Choose **Continue as guest**. You can try moments with Juno, a sample partner, and preview a widget offline. Nothing you send in the preview reaches another person. Use **Try another** to change Juno’s moment.

To test a real pairing, choose **Settings → Exit preview** and stop the running app before continuing. All remaining commands start at the repository root.

## Pair locally

You need Docker with Compose and Node.js 22 or newer for the second-person helper. One Android emulator is enough. The [Compose stack](docker-compose.yml) runs the API, PostgreSQL 18 and a local test mailbox.

### 1. Start the services

```bash
test -f .env || cp .env.example .env
```

In your local `.env`, set `MOLY_DB_PASSWORD` and `MOLY_SECRET` to **different** random values. Run `openssl rand -hex 32` once for each. Keep this file private. If you already have a working environment, keep its values.

```bash
docker compose up -d --build
docker compose ps
curl -fsS http://localhost:8080/actuator/health
```

Wait for `UP` before signing in. If the API is still starting, check `docker compose logs -f api`. The [local API schema](http://localhost:8080/v3/api-docs) and [Mailpit](http://localhost:8025) are available on the host. The database listens on host port `5433` and container port `5432`.

### 2. Create the first account

```bash
(cd mobile && flutter run --dart-define=MOLY_HEARTS=server)
```

1. Choose **Create account** and enter a test email address. Find the six-digit code in [Mailpit](http://localhost:8025). It expires after 10 minutes.
2. Choose a name and character. Create an invite in the app and leave it open. The invite lasts 15 minutes.
3. In a second terminal, replace `YOUR_INVITE_CODE` with the **invite** from the app. The email code only signs you in.

```bash
node infrastructure/dev/partner.mjs signup Juno
node infrastructure/dev/partner.mjs join YOUR_INVITE_CODE
```

### 3. Confirm and send a moment

Confirm Juno in the app. The [helper](infrastructure/dev/partner.mjs) already confirmed on Juno’s side. Now run these commands one at a time.

```bash
node infrastructure/dev/partner.mjs status MISSING_YOU
node infrastructure/dev/partner.mjs send HUG
node infrastructure/dev/partner.mjs show
```

Look for Juno’s moment and the hug. Open **Widgets → Wide** and choose **Add widget**. Android asks for confirmation on supported launchers. On iPhone, add Moly from the Home Screen widget gallery. Tap **Send a hug** on the widget, then run `node infrastructure/dev/partner.mjs show` again to inspect the pair. The helper keeps its test session in the system temp directory. Keep it out of logs and commits.

Stop the stack with `docker compose down`. This keeps the database volume.

<details>
<summary><strong>Connection issues, iPhone setup and delayed widgets</strong></summary>

- **Android emulator** uses `http://10.0.2.2:8080` by default. On the development computer, use `http://localhost:8080`. For Docker running inside WSL, keep that environment running.
- **iOS or a physical phone** needs an API address reachable from that device. Pass `--dart-define=MOLY_API=https://your-api.example` with your own host and no trailing `/v1`. Release builds require HTTPS. Compose binds its services to loopback. See [iPhone setup](docs/widgets/ios-setup.md) for signing and App Groups. The widget targets iOS 17 or later.
- **No code** usually means the app reached a different server or the local API could not reach Mailpit. Check the API logs and the address you entered. Local mail stays in Mailpit.
- **A stale widget** can be waiting for the OS to allow a redraw. Open Moly to refresh the pair and update cached character artwork. Compare the time on the widget with the app and the [device test notes](docs/testing/device-runs.md).

</details>

## Hearts and Shop

![Daily streak with a manual Collect button, five achievements and the avatar shop showing Berry Bunny and Cocoa Bear.](docs/readme/hearts.webp)

*Streak, Achievements and Shop on an iPhone 18 Pro Max simulator with a sample balance. Items marked “Opens soon” are previews.*

Hearts belong to your account. Tap **Collect** for 10 Hearts each day, with 30 extra on every seventh consecutive day. Opening the app alone leaves the reward unclaimed. Five achievements reward milestones such as sharing a first moment or sending hugs on three different days. The current catalog prices **Berry Bunny** at 200 Hearts and **Cocoa Bear** at 150. You keep unlocked avatars after disconnecting.

| What you want to test | Flutter build option | What to expect |
| --- | --- | --- |
| Core app | Omit `MOLY_HEARTS` | No wallet or Shop tab |
| Simulated rewards | `--dart-define=MOLY_HEARTS=sample` | Sign in and open **Get Hearts → Try states**. Test missed days, ads and pretend purchases. The sample balance resets on restart. |
| Persistent wallet | `--dart-define=MOLY_HEARTS=server` | Sign in to a backend with `MOLY_HEARTS=true`. The server records collections, achievements and unlocks. |

The local Compose stack sets `MOLY_HEARTS=true`, `MOLY_NEW_MOMENTS=true` and `MOLY_API_DOCS=true`. It runs billing in **sandbox** mode. Paid Heart packs are a preview. Restart the app with the new build options when switching modes.

<details>
<summary><strong>Rewarded ads and wallet privacy</strong></summary>

Google AdMob is optional and off by default. A server offering ads needs `MOLY_ADS=true`. Use only `--dart-define=MOLY_ADS=test` for development. Google’s sample ads do not credit the real wallet. Never test with live ads.

The current offer is 5 Hearts per verified ad, at least 30 minutes apart, up to three per day. The server credits a reward once after Google’s signed confirmation. A client playback event alone cannot change the balance.

Requesting an ad can share the phone’s IP address and device information with Google. The server removes the ad reference after two days. Wallet history remains until account deletion. The wallet also tracks the check-in day and time zone, streak, achievement counters and unlocks. See [decisions D52–D54 and D62](DECISIONS.md) and the [ad rollout checklist](docs/deployment/README.md#ads).

</details>

## Architecture

```mermaid
flowchart LR
  A["Flutter app"] -->|"Pair requests"| B["Spring Boot API"]
  B -->|"Transactions"| C[("PostgreSQL")]
  A -->|"Snapshot and poses"| W["Native widget"]
  W -->|"Refresh, hug or hi"| B
  B -.->|"Optional change signal"| P["APNs or FCM"]
  P -.->|"Request a refresh"| W
```

### Follow one moment

1. **Tap.** A Flutter screen calls [MolyController](mobile/lib/core/state/moly_controller.dart). The [API client](mobile/lib/core/network/api_client.dart) sends `PUT /v1/pair/status`. A gesture takes a separate path through `POST /v1/pair/interactions`.
2. **Save.** [PairStore](backend/src/main/java/app/moly/pair/PairStore.java) resolves the active pair from the caller’s session. [PairService](backend/src/main/java/app/moly/pair/PairService.java) applies the change and returns the updated pair. The server clock determines expiry.
3. **Refresh.** The other app can fetch `GET /v1/pair`. [WidgetBridge](mobile/lib/core/platform/widget_bridge.dart) passes the snapshot and character poses to native storage. The widget can refresh through `GET /v1/widget/snapshot` while Flutter is closed.
4. **Reply.** A widget credential permits a snapshot and a hug or hi through `POST /v1/widget/gesture`. The widget never needs the full app session.

Android uses Kotlin, Glance and WorkManager. iOS uses Swift and WidgetKit. The OS controls refresh timing, so the widget shows the age or end of a moment. With [APNs](docs/deployment/README.md#pushes-to-iphones) or [FCM](docs/deployment/README.md#pushes-to-android-phones) configured, a change signal can prompt a refresh. Visible notifications are opt-in. Android builds without Firebase configuration still poll.

Read the [architecture notes](docs/architecture/README.md), [widget guarantees](docs/widgets/README.md) and [OpenAPI contract](contracts/openapi/moly.json) for the details.

## Code map

**For contributors and coding agents**, start with the row that matches your task. Check the newest relevant [decision](DECISIONS.md) and the linked implementation before relying on an older roadmap or screenshot.

| Task | Start here | Check alongside it |
| --- | --- | --- |
| Startup, session or navigation | [main.dart](mobile/lib/main.dart) → [app.dart](mobile/lib/app.dart) → [router](mobile/lib/core/routing/router.dart) | [Riverpod state](mobile/lib/core/state/) and [controller tests](mobile/test/controller_test.dart) |
| Sign-in and pairing | [Auth screens](mobile/lib/features/auth/) and [pairing screens](mobile/lib/features/pairing/) | [Server auth](backend/src/main/java/app/moly/auth/), [invites](backend/src/main/java/app/moly/pairing/InviteService.java) and [pairing tests](backend/src/test/java/app/moly/PairingTest.java) |
| Moments and gestures | [Home](mobile/lib/features/home/), [moments](mobile/lib/features/moments/) and [models](mobile/lib/core/model/) | [Server vocabulary and timers](backend/src/main/java/app/moly/pair/Moments.java) and [pair tests](backend/src/test/java/app/moly/PairTest.java) |
| Widget layout | [Flutter preview](mobile/lib/shared/components/widget_picture.dart) | [Android painter](mobile/android/app/src/main/kotlin/app/moly/moly/widget/CardPainter.kt) and [iOS card](mobile/ios/Shared/WidgetCard.swift) |
| Refresh and notifications | [Android workers](mobile/android/app/src/main/kotlin/app/moly/moly/widget/), [iOS widget](mobile/ios/MolyWidget/) and [iOS notice extension](mobile/ios/MolyNotice/) | [Delivery outbox and senders](backend/src/main/java/app/moly/delivery/) and [push tests](backend/src/test/java/app/moly/PushTest.java) |
| Hearts, avatars and plans | [Shop screens](mobile/lib/features/hearts/), [sample state](mobile/lib/core/state/hearts.dart) and [wallet](mobile/lib/core/state/wallet.dart) | [Server ledger and ads](backend/src/main/java/app/moly/hearts/), [billing](backend/src/main/java/app/moly/billing/) and [wallet tests](mobile/test/wallet_test.dart) |
| Themes and artwork | [Personalize](mobile/lib/features/personalize/), [source art](assets/source/) and [art tools](design-system/scripts/) | [Bundled assets](mobile/assets/) and [look tests](mobile/test/looks_test.dart) |
| Copy and translation | [English template](mobile/lib/core/localization/app_en.arb) and [locale files](mobile/lib/core/localization/) | [Android strings](mobile/android/app/src/main/res/values/strings.xml) and [iOS strings](mobile/ios/MolyWidget/en.lproj/Localizable.strings) |
| API or schema | [Spring Boot packages](backend/src/main/java/app/moly/) and [Flyway migrations](backend/src/main/resources/db/migration/) | [Backend tests](backend/src/test/java/app/moly/) and [OpenAPI test](backend/src/test/java/app/moly/OpenApiTest.java) |

### Rules to preserve

- **Pair isolation.** Verify the session’s active pair on the server. Reject a mismatched pair ID. After logout or disconnect, an in-flight response must never restore cached partner data.
- **Ordering and retries.** Keep one `Idempotency-Key` per tap and reuse it for retries. Ignore older pair revisions. Check the status version when editing a timer. Don’t queue offline moments for later delivery.
- **Widget consistency.** Update the Flutter preview, Kotlin painter and Swift card together. Check both sizes, long names, large text and saved settings from earlier versions.
- **Wallet integrity.** Let the server determine the collection day, price and balance. A repeated request must never award or spend Hearts twice.

### Shared files and migrations

| Change | Source and regeneration command |
| --- | --- |
| Colors, typography, catalog or character options | Edit [theme.json](theme.json), [catalog.json](contracts/catalog.json) or [character-manifest.json](contracts/character-manifest.json). Run `node design-system/scripts/generate.mjs` and review the generated diff. |
| Flutter strings | Edit the ARB files, then run `(cd mobile && flutter gen-l10n)`. Update native widget translations separately. |
| HTTP contract | Change the server and its tests first. For an intentional contract update, run `(cd backend && ./mvnw test -Dtest=OpenApiTest -Dcontracts.write=true)`. Review the resulting JSON and affected clients. |
| Database | Add the next versioned SQL migration. Leave previously applied migrations intact. |

## Run checks

Run the checks that cover your change. Flutter commands assume `flutter pub get` has run in `mobile/`.

```bash
# Shared design tokens, generated copies and contrast
node design-system/scripts/generate.mjs --check

# App logic, screen layouts, accessibility and localization
(cd mobile && dart format --output=none --set-exit-if-changed lib test)
(cd mobile && flutter analyze && flutter test)

# PostgreSQL integration and API contract tests, with Java 25 and Docker
(cd backend && ./mvnw test)
```

| Native check | Command | Requirements |
| --- | --- | --- |
| Android widget | `(cd mobile/android && ./gradlew app:testDebugUnitTest)` | Android SDK and JDK. Run an Android Flutter build first if the wrapper is missing. |
| iPhone and WidgetKit | `bash mobile/ios/check.sh` | macOS, Xcode and simulator. This replaces `ios-result/` with fresh logs and pictures. |

For UI work, inspect the [screen tests](mobile/test/screens_test.dart) and verify the changed flow on a device. For widget changes, record what appeared on the launcher and when. See the [testing guide](docs/testing/README.md) and [device run log](docs/testing/device-runs.md).

## Project references

- **Product and visual direction** · [Product specification](couple_companion_product_spec.md) · [Plan](Plan.md) · [Approved design](Moly-Final.html)
- **Development history** · [Decisions](DECISIONS.md) · [Changelog](CHANGELOG.md) · [Progress](PROGRESS.md) · [Tasks](TASKS.md) · [Development plan](DEVELOPMENT_PLAN.md)
- **Operations** · [Deployment and backups](docs/deployment/README.md) · [Production infrastructure](infrastructure/production/) · [Local development tools](infrastructure/dev/)

The [changelog](CHANGELOG.md) lists 1.0 as unreleased. The app galleries show iPhone simulator captures with test data. Local setup requires no store purchases, paid ads or production credentials.
