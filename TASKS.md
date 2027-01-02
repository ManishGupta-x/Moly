# Tasks

Tick when it works **and** is tested. Results go into [PROGRESS.md](PROGRESS.md).

## Needs the owner

- [ ] Look at the app and confirm decision D15 (what was taken from the reference picture and what was left out)
- [x] Create a Firebase project, for faster widget updates and notifications on Android (D61)
- [x] AWS account, and whether its credits cover Lightsail: they do
- [ ] A domain, bought outside AWS. Only a public launch waits for it
- [x] Say yes to the server: US$12 a month from the credits (D17)
- [x] Gmail app password and the access key for backups, typed in on the server
- [ ] By the end of May 2027: upgrade the AWS account or move. Access ends on 29 June 2027
- [ ] Mac with Xcode, Apple Developer account and an iPhone, for everything iOS
- [ ] Check the name "Moly" in both stores and trademark registers
- [ ] Two real Android phones for a week of ordinary use. One has run Moly for the first time

- [x] Expansion: plan names are Free, Plus, Pro and Lifetime (D30)
- [ ] Expansion: approve the planned prices, or change them (D30)
- [ ] Expansion: say yes to putting it on the test server

## Expansion: moments, looks, widgets, plans

Built and tested on the development computer. Not on the test server, not in a store.

- [x] Six more moments with timers, on server and app, behind `MOLY_NEW_MOMENTS`
- [x] Themes, rooms, postcards, outfits, saved looks, timetable
- [x] Ten widget designs on Android, each placed widget with its own look
- [x] Plans on the server and in the app, with the sandbox shop
- [x] iPhone widget written with the same designs
- [x] iPhone widget: build and native tests on a Mac
- [x] iPhone widget: look at the pictures of the free designs
- [ ] iPhone widget: look at the pictures of the paid designs, which the first run replaced with free ones
- [x] iPhone widget: on the Home Screen of two simulated iPhones, with every kind of refresh ([device-runs](docs/testing/device-runs.md))
- [x] iPhone widget: a refusal while Moly renews its key doesn't wipe it, all widgets forget a partner together, a chosen design needs one tap, the pill fits its words
- [x] Android widget: look at Moonlight, whose cat is now a picture in front of the character
- [x] Android widget: a chat with a hug button like the iPhone's (D34), with the time together (D33), painted with Moly's own letters (D42)
- [x] iPhone widget: send a hug or a hi from it, and see one that arrives (D34)
- [x] Offer "Hi" in the app too, where the server knows it (D40)
- [ ] iPhone widget: on a real iPhone, does the age go on counting while one looks at it? In simulators it can stop, and once the line was empty ([device-runs](docs/testing/device-runs.md))
- [ ] Server: run the tests with the anniversary, the gestures from a widget and moments of one's own in them. They were written without Java 25 at hand
- [ ] Android widget: the same change for a refusal (`RefreshWorker.kt`) has been built. Try it
- [x] Android: moment ends while the app is killed, with the new widget
- [ ] Android: update from the old version, the placed widget keeps the postcard look
- [ ] Android: resized widgets, timetable at its time. 200% text and hidden have been looked at
- [ ] Two phones: timers, replies and plans from both sides
- [ ] Google Play and App Store: products, receipt check on the server, "Manage subscription"

## Ideas for the next version

Collected on 2026-12-30 and compared with version 0.2. Ticked ones are already in it.

### Decide first

- [ ] Hearts: how people get them (bought, earned or both), and whether outfits move from the plans to hearts. The idea: items cost hearts, plans cover everything else
- [ ] Shop and gifts were left out on purpose (D15). Confirm that this changes. "N days together" did (D33)
- [ ] Sleeping that ends by itself: the spec rules out guessing sleep from phone use (§9.1, §10). Gentler: Moly asks "Are you awake?" when it is opened
- [ ] Guests without a "Preview" label: how they still know that Juno isn't a real person (D18)
- [ ] Photos: where they are stored, how to report or block one, and that a saved photo outlives its 24 hours
- [ ] Rooms: who can see what, and whom the widget shows

### Look and feel

- [ ] Sign-in: three bars at the top that show the progress (email, code, character)
- [ ] The full app instead of a preview: the strip above the tabs is gone, the "Nothing sent" notes are left. Tapping something that needs an account opens sign-in at once, then continues there. Today a dialog comes first
- [x] More gradient colors: behind every page and on the main buttons, in all twelve themes
- [ ] More scrolling. Home and most pages scroll already, so first name the screens that feel too fixed
- [x] Smooth animations for the characters (D46)
- [x] Smooth animations for the pictures of the moments (D46)
- [x] New app icon: the Blush heart, also on the opening screens and on widgets without a partner. Seen on a simulated iPhone, not yet on an Android phone
- [ ] More colorful widgets. 0.2 has ten designs and twelve themes: look at them on a real phone and note what is still too plain

### New features

- [x] Travelling and playing a game, as new moments with their own pictures
- [x] Moments of one's own, with a name and a drawing or an emoji
- [x] Anniversary: enter the date, then see how many days together in the app and on the widget (D33). The Android widget shows it since D42
- [ ] Share a photo that disappears after 24 hours, shows on the widget and can be saved to the phone
- [ ] Sleeping ends when the phone has been used for a minute. Check first what Android and iPhone allow
- [ ] Rooms for three partners or for friends. The largest item: the database allows two people per couple and one couple per person

### Plans, hearts and gifts

- [x] Paid plans: buying, restoring and renewing through RevenueCat, switched off (D63)
- [ ] Paid plans: products in both stores, and everything else under "Plans" in [docs/deployment/README.md](docs/deployment/README.md)
- [ ] RevenueCat handles the subscriptions, instead of our own receipt checks with Google and Apple
- [ ] Hearts as the currency in the app
- [ ] Buy with hearts: clothes, new avatars, new phones. Clothes are only colors today, a new shape needs all sixteen poses
- [ ] Jewelry and other gifts for the partner, bought with hearts
- [ ] Gift a membership to the partner or to friends. A plan already covers the partner while paired. Check what the stores allow

### Advanced

- [ ] Togglz, to switch features on and off while the server runs. Today `MOLY_NEW_MOMENTS` is the only switch and needs a restart. Check that it supports Spring Boot 4.2

### Already in 0.2

- [x] Add a widget straight from the app (Android). iOS allows no app to do this, so Moly explains the steps
- [x] Instructions for adding the widget to the home screen, since D45 with a real picture for every step
- [x] A guide for someone new, once and with "Skip" (D45)
- [x] Continue without signing in and explore the app
- [x] In a meeting, with a timer
- [x] More moments: studying, deep focus, on my way, taking a break, need a hug
- [x] And six more: thinking of you, love you, eating, working out, watching a show, not feeling well (D38)
- [ ] Poses of their own for those six and for travelling. Eating and playing have one, the others borrow
- [x] Pages and tabs fade, nothing slides
- [x] Own pictures for the sun and every other moment, no emojis
- [x] "10s ago" and "2 mins ago" instead of 21:09. The widget counts in minutes. Moments with an end also say until when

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
- [x] A way in without an account, and a widget hint on home after pairing
- [x] App settings: language (D47), about
- [x] Terms of use and privacy policy in the app. New accounts have to tick the terms (D26)
- [ ] **Before anyone outside the test signs up:** fill in everything in double brackets in `mobile/assets/legal`, and have a lawyer read both texts. Until then both pages say that they are a draft
- [ ] Keep on the server which terms an account agreed to, and when. So far only the phone knows
- [ ] Ask again when `Legal.version` changes, and ask accounts from before it existed
- [ ] Erase accounts that never got a character
- [ ] Privacy policy at a public address, for the App Store and Google Play
- [ ] Finish an offline disconnection in the background, without waiting for the app to be opened
- [ ] List of signed-in devices, with "log out everywhere"
- [x] iPhone: quiet pushes that refresh the widget and the open app, tried between two simulators (D31)
- [x] Server: APNs sender behind `PushSender`, a column for the widget's own address, no more than about three background pushes an hour (D57)
- [x] Apple push key on the server
- [x] Notifications on iPhones, with a question, two switches and words that the phone writes itself (D58)
- [ ] On a real iPhone: how long news takes with Moly open, closed and swiped away, and whether the partner's picture shows in a notification
- [x] Android: the same notifications and quiet pushes, with Firebase, app and server (D61)
- [ ] Google's key on the server, and `google-services.json` in the builds for friends
- [ ] On a real Android phone: how long news takes with Moly closed and swiped away, also on a maker with a strict battery saver
- [ ] More hairstyles (each one is a new set of sixteen poses)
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
- [x] Dark mode: Midnight and other dark themes
- [x] Thirteen more languages, one of them written right to left (D47)
- [ ] Have each language read by someone who speaks it
- [ ] Load test
