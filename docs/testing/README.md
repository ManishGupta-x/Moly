# Testing

| What | Command | Needs |
|---|---|---|
| Backend, against a real PostgreSQL | `cd backend && ./mvnw test` | Java 25, Docker. On this PC run it inside WSL |
| The same without Docker, against a PostgreSQL 18 that is running | `MOLY_TEST_DB=running MOLY_DB_URL=jdbc:postgresql://127.0.0.1:55432/moly ./mvnw test` | Java 25, an empty database of the user `moly`. Its content is deleted |
| Rewrite the API contract after a deliberate change | `./mvnw test -Dtest=OpenApiTest -Dcontracts.write=true` | same |
| App: state rules, every screen at 200% text, tap targets, labels | `cd mobile && flutter test` | Flutter |
| The same without the languages, while features are still being added | `flutter test --exclude-tags languages` | Flutter |
| Static analysis and format | `flutter analyze`, `dart format --set-exit-if-changed lib test` | Flutter |
| Theme and manifest copies are current, text contrast | `node design-system/scripts/generate.mjs --check` | Node |
| Android widget: whose colors hold when, and when a plan ends | `cd mobile/android && ./gradlew app:testDebugUnitTest` | Android Studio's Java |
| iPhone: build, start, native tests, a picture of every widget design | `bash mobile/ios/check.sh` | a Mac, or GitHub by hand: Actions, iOS, Run workflow |
| Two people end to end | below | emulator, Docker |

## Two people on one computer

`infrastructure/dev/partner.mjs` plays the second person through the real API, and reads sign-in codes from the local mailbox (<http://localhost:8025>).

```bash
docker compose up --build                                  # keep this window open
node infrastructure/dev/partner.mjs signup Juno
node infrastructure/dev/partner.mjs join K7M4RX2P          # the code the app shows
node infrastructure/dev/partner.mjs status SLEEPING 5      # five minutes
node infrastructure/dev/partner.mjs send HUG
```

The local server has the new moments and the sandbox shop switched on. The debug app is called "Moly dev" and sits beside a real one.

Android's widget asks every one to two minutes while the phone is in use, and there is a second refresh about every 30 to 60 minutes. To test the background path without waiting, kill the app, move the emulator's clock forward by 35 minutes and force the job (find its id with `adb shell dumpsys jobscheduler | grep app.moly`). Without moving the clock WorkManager silently skips a job that isn't due:

```bash
adb root && adb shell settings put global auto_time 0
adb shell 'date @$(($(date +%s) + 2100))'
adb shell cmd jobscheduler run -f -n androidx.work.systemjobscheduler app.moly.moly <id>
```

Hearts are off. To see the real wallet (D52), build with `--dart-define=MOLY_HEARTS=server`, and switch them on for the server with `MOLY_HEARTS=true`. `--dart-define=MOLY_HEARTS=sample` shows made-up ones (D51), with everything that doesn't exist yet. There *Get Hearts*, *Try states* shows what would take days: the seventh day, a missed one, no ad, a payment that waits, a refund.

Results from devices belong in [device-runs.md](device-runs.md).
