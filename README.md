# Moly ♡

*Little moments of love.*

Moly shows your partner's little character on your home screen, next to the moment they chose to share: awake, in a meeting until four, missing you or on my way. You can answer with a hug, a kiss or a few words. There is no chat, no location, no "last seen", no streaks and no alerts.

**Status:** working prototype. Android and the backend run end to end on a development computer. iOS compiles, but hasn't run on an iPhone yet. See [PROGRESS.md](PROGRESS.md).

## Run it

You need Docker, Node 22, Flutter 3.50 and an Android emulator.

```bash
cp .env.example .env            # then replace both values
docker compose up --build       # API on :8080, test mailbox on http://localhost:8025
cd mobile && flutter run        # Android emulator
```

Sign-in codes arrive in the test mailbox. To play the second person without a second phone:

```bash
node infrastructure/dev/partner.mjs signup Juno
node infrastructure/dev/partner.mjs join <code from the app>
node infrastructure/dev/partner.mjs status MISSING_YOU
```

On this Windows PC Docker runs inside WSL, so start `docker compose` there and keep its window open. WSL stops the containers when nothing is using it.

## Where things are

| | |
|---|---|
| `mobile/` | Flutter app, native Android widget (Kotlin), native iOS widget (Swift) |
| `backend/` | Java, Spring Boot, PostgreSQL |
| `contracts/` | API contract (generated) and the list of character options |
| `design-system/`, `theme.json` | one theme, turned into Dart, Kotlin, Swift and Android XML |
| `assets/source/` | original artwork |
| `infrastructure/dev/` | the second person for local testing |
| `infrastructure/production/` | server setup for AWS Lightsail, with backups |
| `docs/` | [architecture](docs/architecture/README.md) · [widgets](docs/widgets/README.md) · [testing](docs/testing/README.md) · [deployment](docs/deployment/README.md) |

**Product and design:** [couple_companion_product_spec.md](couple_companion_product_spec.md), [Plan.md](Plan.md), [Moly-Final.html](Moly-Final.html) (approved design). These are the source of truth and aren't changed by development.

**Project log:** [DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md) · [TASKS.md](TASKS.md) · [PROGRESS.md](PROGRESS.md) · [DECISIONS.md](DECISIONS.md) · [CHANGELOG.md](CHANGELOG.md)
