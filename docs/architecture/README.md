# Architecture

```
 mobile/ (Flutter)                         backend/ (Spring Boot)          PostgreSQL
 ┌────────────────────────┐   HTTPS/JSON   ┌───────────────────────┐      ┌──────────┐
 │ screens ► MolyController├──────────────►│ auth  profile  pairing│─────►│ V1…V5    │
 │              │          │  access token │ pair  delivery        │      │ outbox   │
 │              ▼          │               └──────────▲────────────┘      └──────────┘
 │ WidgetBridge ► native   │   widget token (read-only)│
 │   store ► widget ───────┼───────────────────────────┘
 └────────────────────────┘
```

**The server decides.** Every write answers with the complete pair and a `revision`. The app keeps one state object, `MolyState`, and ignores older revisions. The router derives the allowed screens from its `phase`, so no screen decides for itself whether someone is signed in or paired.

**One couple can't see another.** No service trusts a `pairId` from the app. `PairStore` finds the caller's active pair from the session, and a different id is refused with `PAIR_CHANGED`. The tests try every endpoint with a third account.

**Writes are safe to repeat.** Each tap has an `Idempotency-Key`. After a lost answer the app asks once more with the same key, then shows a failure. Moments are never queued for later, because "I'm awake" sent three hours late would be wrong.

**Status and response are separate.** A status is what someone is doing, with an end time. A response (hug, kiss, …) is a small event. Sending a hug never changes a status.

| Topic | Where |
|---|---|
| API | [contracts/openapi/moly.json](../../contracts/openapi/moly.json), generated from the code. The build fails if it is out of date |
| Database | `backend/src/main/resources/db/migration/`, commented in place |
| Colours, spacing, type | [theme.json](../../theme.json) ► `design-system/scripts/generate.mjs` ► Dart, Kotlin, Swift, Android XML |
| Character options | [contracts/character-manifest.json](../../contracts/character-manifest.json), used by app and server |
| Character pictures | `assets/source/` ► `design-system/scripts/build_art.py` ► `mobile/assets/` |
| Words | `mobile/lib/core/localization/app_en.arb`. Widgets: `strings.xml`, `Localizable.strings` |
| Widgets | [../widgets/README.md](../widgets/README.md) |

## Security

- **Sign-in** uses a code by email: 10 minutes, few attempts, rate limited. There are no passwords. The server creates, sends and checks the codes itself.
- **Tokens** are random and stored only as hashes, so a session can be ended at once. Access lasts 30 minutes. Refresh lasts 60 days, changes on every use, and reuse of an old one ends the session.
- **Invites** are stored as hashes, work once, last 15 minutes, and need a yes from both people.
- **On the phone**, tokens live in Keystore/Keychain, backups are off, and release builds refuse plain HTTP.
- **Logs** are written without names, codes, moments or tokens. An unexpected error is logged with its stack trace, whose message could quote a database value.
