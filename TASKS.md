# Tasks

Tick when it works **and** is tested. Results go into [PROGRESS.md](PROGRESS.md).

## Needs the owner

- [ ] Look at the app and confirm decision D15 (what was taken from the reference picture and what was left out)
- [ ] Create a Firebase project, for faster widget updates
- [x] AWS account, and whether its credits cover Lightsail: they do
- [ ] A domain, bought outside AWS. Only a public launch waits for it
- [x] Say yes to the server: US$12 a month from the credits (D17)
- [x] Gmail app password and the access key for backups, typed in on the server
- [ ] By the end of May 2027: upgrade the AWS account or move. Access ends on 29 June 2027
- [ ] Mac with Xcode, Apple Developer account and an iPhone, for everything iOS
- [ ] Check the name "Moly" in both stores and trademark registers
- [ ] Two real Android phones for a week of ordinary use. One has run Moly for the first time

## Server on AWS Lightsail (decision D17)

- [x] Production setup with HTTPS, firewall, health checks, secrets, encrypted backups and restore. Tried locally, see [docs/deployment](docs/deployment/README.md)
- [x] Script that creates the AWS resources, cost alerts first. Checked offline, never run
- [x] Create the server and deploy the private test
- [x] First backup in S3
- [ ] Real mailbox gets a code
- [ ] Before a public launch: move to a domain
- [ ] With the domain: send codes from it (SES needs production access)
- [ ] Restore one backup on the real server
- [ ] Uptime check from outside
- [ ] Small website for privacy policy, support and invites, optionally on Amplify

## Phase 3: complete MVP

- [x] Explore the app without a partner (D18)
- [x] Account deletion in the app and on the server, with a week to change one's mind (D19)
- [ ] Confirmation email after an account deletion
- [ ] Data export
- [ ] Onboarding pages between welcome and sign-up, and a widget hint on home after pairing
- [ ] App settings: language, about, licences, privacy text
- [ ] Finish an offline disconnection in the background, without waiting for the app to be opened
- [ ] List of signed-in devices, with "log out everywhere"
- [ ] FCM sender behind `PushSender`, token registration in the app, stale-token cleanup
- [ ] More hairstyles and outfits (each hairstyle is a new set of six poses)
- [ ] Android widget: instrumented tests for `WidgetStore` and drawing. So far only checked by hand
- [x] Release signing for Android reads `android/key.properties`
- [ ] Create the upload key, after the owner's yes
- [ ] CI that runs all checks from [docs/testing](docs/testing/README.md)

## Phase 2: iOS part

- [x] Widget target in the Xcode project
- [ ] Follow [docs/widgets/ios-setup.md](docs/widgets/ios-setup.md) on a Mac
- [ ] Android ↔ iPhone in both directions (spec §18, criterion 8)

## Phase 4: hardening

- [ ] Real devices: Pixel, Samsung and one maker with strict battery saving, following Plan.md §7
- [ ] TalkBack and VoiceOver with someone who uses them
- [ ] Dark mode (colours need an approved design first)
- [ ] Second language, including one written right to left
- [ ] Load test
