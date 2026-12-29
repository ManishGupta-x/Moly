# Decisions

Newest first. Each entry says what was decided, why, and when to look at it again.

**D19 · Deleting an account needs a fresh emailed code and has a week to change one's mind (2026-12-29).** It ends the pairing and every session at once. After 7 days everything personal is erased, unless the person signs in again. The spec gives no number, so 7 days is our choice. A restore from backup repeats deletions that are newer than the backup.

**D18 · People can explore the whole app before they have a partner (2026-12-29).** Asked for by the owner. The real screens open with a sample partner, Juno, who lives only in the app's memory. Every real action goes through one check in `MolyController`, which refuses it, and the app then says that a partner is needed and offers to invite one. The home page always says that Juno is a sample, so nobody mistakes Juno for a real person.

**D17 · One AWS Lightsail server in Mumbai runs everything (2026-12-29).** Chosen by the owner, on the condition that the AWS credits cover Lightsail. They do. Created on 2026-12-29 as a **private test**.

- *Shape.* One 2 GB server with Caddy for HTTPS, the unchanged Spring Boot server and PostgreSQL 18, in Docker Compose. Locally the three used about 310 MB together.
- *Cost.* US$12 a month plus cents, from US$100 of credits. The free plan ends on 29 June 2027 and AWS then closes access unless the account is upgraded. Details in [docs/deployment](docs/deployment/README.md).
- *Price of being cheap.* One machine: an outage takes everything down. *Revisit before a public launch.*
- *Backups* are encrypted on the server with a key it can't use for reading, every hour, kept 7 days in S3 with an upload-only account. Moments, sessions and codes are left out. A restore pauses sharing for every couple, so nobody who has separated since is shown to the other again.
- *IPv4 only,* so that one firewall and one kind of client address have to be right for the rate limits.
- *Sign-in* stays as in D5. During the private test a Gmail account made only for Moly sends the codes: no domain is needed, and it reaches anyone, unlike a new SES account. Google allows roughly 100 to 500 mails a day. *Before a public launch:* an own domain, through SES or another provider.
- *Address.* During the test the free `<address-with-dashes>.sslip.io`. A third party runs that name, so it is not for a public launch: builds contain the address.
- *Rejected:* Amplify's backend and Cognito (a rewrite of working sign-in and pairing), Oracle's free servers (the owner decided against them), and a load balancer with managed containers and database (very roughly US$45 to 55 a month). Amplify stays an option for web pages.

**D16 · Ended moments leave the widget through a non-waking alarm, not WorkManager.** Measured on the Android 16 emulator: a WorkManager job that was due stayed waiting for more than two minutes, because Android holds a lone background job for up to 31 minutes. An alarm window is limited to about ten minutes, needs no permission and doesn't wake the phone.

**D15 · Home follows the owner's reference picture, the partner screen follows Moly-Final.html.** The picture gave the room, the two characters and the action tiles. Colours and font stay as in `theme.json`. Left out because they conflict with the spec: the "Online" dot (no last seen), the shop, gifts, memories, the four-tab bar and "together for N days". *Owner can overrule.*

**D14 · The widget uses the system font on Android.** Glance can't load custom fonts. Drawing text into a picture would break text size and screen readers.

**D13 · The app draws the widget's pictures.** Six PNG files per look are rendered once and handed over. The native side needs no copy of the recolouring rules.

**D12 · Characters are finished pictures with grey layers for skin, hair and outfit.** Each layer is multiplied by the chosen colour. Two characters × 6 × 5 × 5 colours look hand-painted at any choice. A new hairstyle needs its own set of six poses.

**D11 · A look is a small map checked against `contracts/character-manifest.json`.** New options need no database change. An app that doesn't know an option falls back to a default.

**D10 · No push provider yet.** No Firebase or Apple account exists. The outbox records `PUSH_NOT_CONFIGURED` instead of pretending. Open apps ask every 20 seconds, widgets about every 30 to 60 minutes. *Revisit when the owner creates the accounts.*

**D9 · Invite codes only, no links.** Links that open the app need a verified domain. *Revisit with the domain.*

**D8 · Failed changes are reported, never queued.** "I'm awake" arriving three hours late would be wrong. The one exception is disconnecting: it takes effect on this phone at once, and is repeated whenever Moly is open until the server knows, even after logging out and in again.

**D7 · The widget has its own read-only token.** If it leaked, someone could read one snapshot. They couldn't write anything or see the account.

**D6 · Random tokens stored as hashes instead of JWT.** Logging out and disconnecting take effect immediately, and there is no signing key to protect. The cost is one indexed lookup per request.

**D5 · Sign-in by emailed code.** No password to steal or forget, and no paid identity provider. *Revisit for Apple and Google sign-in.*

**D4 · `app.moly.moly` is the application id.** It can change until the first store release and never after.

**D3 · Versions.** Flutter 3.50, Kotlin 2.4, Android Gradle Plugin 9.3, Glance 1.2, WorkManager 2.12, Spring Boot 4.2, Java 25, PostgreSQL 18: all stable releases that are documented to work together.

**D2 · Folder names follow the brief** (`backend/`), routes and default durations follow Plan.md.

**D1 · One source each.** Requirements live in the spec and Plan.md, looks in `theme.json`. Code is generated from `theme.json` and checked, never copied by hand.
