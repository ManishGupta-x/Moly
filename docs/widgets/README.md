# Widgets: what is guaranteed and what is not

Neither Android nor iOS lets an app redraw a home-screen widget whenever it wants. Moly is built around that. Every widget says how old a moment is, and no text in the app promises when an update arrives.

| | Guaranteed | Best effort |
|---|---|---|
| Both | A widget never shows a moment that had already ended **when it was drawn** | How soon a new moment appears |
| Both | After this phone disconnects or logs out, the partner's name and picture are deleted from it at once | How soon the *other* phone notices (its next refresh) |
| Both | An older answer never replaces a newer one | Taking an ended moment off the screen at the exact minute |
| Both | The age next to a moment keeps counting while Moly isn't running, or the widget says at what time it was shared | The age can be up to a minute behind |
| Android | A redraw is requested right after the open app receives a change | While the phone is in use it asks every one to two minutes, and right away when it is picked up after a while (D49). While the phone sleeps it doesn't ask. Below that is a refresh requested every 30 minutes, which Android may hold for up to 31 more. Battery saver and some manufacturers delay both, and a force-stopped app gets none |
| iOS | The timeline contains the end of the moment, so no refresh is needed to remove it | Reloads come from a daily budget, typically 40 to 70 for a widget people look at often |

Moments that people plan around (a meeting, free for a call, …) always print their end, so a late redraw still can't suggest that they go on.

## Looks

Ten designs, defined once in [contracts/catalog.json](../../contracts/catalog.json): the painting, where the character and the words go, and the plan it belongs to. On an iPhone a widget is one picture without words (scene, character, whatever stands in front of the character) with real text on top. On Android the words are painted into the picture, because a home screen shows no letters but the phone's own (D42). Both can be translated, enlarged and read aloud.

- Every placed widget has its own design, color, nickname and anniversary on or off, and "less decoration". A new choice needs a default in `WidgetLook.init(from:)` and in `WidgetLook.of` in Kotlin, or the look somebody saved earlier can't be read any more.
- Colors: as painted, like the app (also its timetable and dark mode), by moment, or one theme. The painting is recolored by code, the character never.
- When a plan ends, the widget stays, in the closest free design.
- With large text the ornament goes first, then the name, and only then the text gets smaller. The moment stays, with its end and its age. The small widget has room for one of the two: the end, or the age of a moment without one.
- The wide widget is a small chat (D34): the name, a bubble with the drawing of the moment, what they say, its end if it has one, and its age, and a button that sends a hug, or says hi while nothing is shared. `Measure` has two sizes for its parts: the usual one, and a roomy one for Moonlight, with the days next to the name. The words are in `Localizable.strings`, `strings.xml` and, for the preview in the app, in `app_en.arb`. The places are in `roomy`. All numbers are the same in `WidgetCard.swift`, `CardPainter.kt` and `widget_picture.dart`: change all three.
- The name, the bubble and the button begin at the same place, and the bubble and the button are equally wide, whatever is said. The tail points at the character, whichever side that is on. In Bloom and Night Garden, with the partner in the middle, the two are next to each other below. `Panel` decides how much of the scene shines through.
- The small widget is the partner, the name above the head, and one bubble (`caption` in Swift, `little` in Kotlin, `_note` in Dart). `smaller` moves the character down in scenes without a painted frame, so that the name never lies on the hair. Nothing shines through the bubble, because the partner is behind it. On a tinted Home Screen, where it has to be see-through, the character ends above it.
- On a narrow paper the drawing becomes smaller before the words do. The tests draw every design with the longest words there are: look at `widgets.png` after changing anything.
- Text goes through `line`, which gives it the height of its letters: Baloo asks for more room above and below, unevenly, and gaps then never look the same. Baloo has no heart either, so never write ♡ on a widget. `heart` draws the one from the name Moly.
- How long the two have been together (D33) is only a number with a tiny calendar ("2y 2d"), in a corner of a wide widget where it covers neither a face nor any words (`sign`), or next to the name in Moonlight. A small widget only reads it aloud. "Show anniversary" leaves it out (D39). `Together` counts it, in Swift, Kotlin and Dart. At midnight it changes by itself.

| | Android | iPhone |
|---|---|---|
| Choose the look | In Moly. The phone's own dialog shows the chosen widget, then asks | In Moly for all, or *Edit Widget* for one |
| Add it | Moly asks the phone. Only a widget that is really there counts as added. Where a launcher can't be asked, Moly explains the steps | iOS allows no app to do this. Moly explains the steps |
| Age | `DateTimeView`, "2m ago" (D21) | SwiftUI relative date |
| Widgets from before 0.2 | Keep a cream postcard look | none were released |

Known limits on Android: when the phone turns dark by itself, a widget that follows the app changes with its next refresh. Force-stopping an app in the settings turns its widgets grey, for every app.

## How it works

```
Flutter app ──show(snapshot) + 14 pose pictures──► app-private store ──► widget
                                                       ▲
RefreshWorker / TimelineProvider ──GET /v1/widget/snapshot with the widget's own token
  GestureIntent / GestureWorker ──POST /v1/widget/gesture, a hug or a hi, the only things that token can send
```

- The widget never starts Flutter. The app draws the partner's fifteen poses once per look and stores them as PNG files.
- The widget has its own token. It can read the snapshot and send a hug or a hi (D34) and nothing else, lasts 30 days, and dies with the session. It is encrypted with an Android Keystore key, or kept in the iOS Keychain.
- Disconnecting also deletes the token on this phone. The server may not know yet, so the widget must not be able to ask.
- `epoch` rises whenever the pair or account is forgotten. A download that started earlier may no longer write, so a disconnect can't be undone by a slow answer.
- `404` means "not paired any more" and deletes the partner. `401` also deletes the token. Any other failure keeps the last picture with its time.
- "Hide on this phone" shows a heart instead of the partner. It is local and doesn't stop sharing.

| | Android | iOS |
|---|---|---|
| Code | `mobile/android/app/src/main/kotlin/app/moly/moly/widget/` | `mobile/ios/MolyWidget/`, `mobile/ios/Shared/` |
| Sizes | 2×2 and 4×2, both resizable | small, medium, lock-screen rectangle |
| Font | Baloo 2, painted. The age has the system font, because the home screen counts it | Baloo 2 |
| Needs | Android 7 | iOS 17 (D24) |
| Status | Seen on an Android 16 emulator, see [device-runs](../testing/device-runs.md) | Seen on two simulated iPhones, see [device-runs](../testing/device-runs.md). Not on a real one yet, see [ios-setup.md](ios-setup.md) |

## Push

**iPhone, built on 2026-12-30:** the app tells the server its addresses (`PUT /v1/me/device`, with a `widgetToken` from iOS 26 on). A push says only "there is news". `Push.swift` then fetches the snapshot and redraws every widget, or tells the open app. Nothing is shown and nobody is asked for permission (D31). `PracticePush.swift` exists only in simulators.

**The server's part, built on 2027-01-02 (D57):** `ApnsSender` tells the widget and the app, each at its own address. It waits for a key from the Apple Developer account, see [Pushes to iPhones](../deployment/README.md#pushes-to-iphones). Not tried with a real iPhone yet.

**Notifications (D58):** whoever said yes gets one for what was meant for them: "I miss you", "I need a hug", a hug. The server sends only "there is something". `MolyNotice`, a small part that iOS starts even after Moly was swiped away, fetches the snapshot, writes the words, and has every widget drawn anew. So the widget hears of these at once, also before iOS 26. `simctl push` never starts that part. In a simulator `PracticePush.swift` does its work with the same code, and Apple's own [push console](https://icloud.developer.apple.com/dashboard/notifications) reaches the real one: the address is what `Push.registered` gets.

**Android (D61):** `FcmSender` tells a phone through Google, and `PushService.kt` does there what `Push.swift` and `MolyNotice` do on an iPhone. What the server needs for it: [Pushes to Android phones](../deployment/README.md#pushes-to-android-phones).

The backend queues a hint for each change and marks it `PUSH_NOT_CONFIGURED` when it has no key. Without pushes the app asks every 20 seconds while it is open, Android's widgets every one to two minutes while the phone is in use, and the iPhone's about every 30 to 60 minutes. Push would make updates faster but not instant: normal-priority messages wait during Doze, and high priority is reserved for visible notifications.

What Apple offers, read on 2026-12-30:

| | From | What Apple says about it |
|---|---|---|
| Timeline (used today, every 30 min) | iOS 14 | About 40 to 70 refreshes a day for a widget people look at often |
| Widget push: the server tells the widget to refresh, with Moly closed | iOS 26 | Has a budget too, arrives when iOS sees fit, and doesn't replace the timeline |
| Background push: wakes the app, which redraws the widget | iOS 7 | Not guaranteed, no more than two or three an hour, and one that is still waiting is thrown away when the app is killed |
| Live Activity on the lock screen and in the Dynamic Island | iOS 16.1 | Made for live news, ends after 8 hours |

None of them makes a widget real time. All pushes need a paid Apple Developer account.

## Sources

- [WidgetKit: keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [WidgetKit: push notifications for widgets](https://developer.apple.com/documentation/widgetkit/updating-widgets-with-widgetkit-push-notifications)
- [Background pushes on iOS](https://developer.apple.com/documentation/usernotifications/pushing-background-updates-to-your-app)
- [Live Activities](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities)
- [Glance: manage and update](https://developer.android.com/develop/ui/compose/glance/glance-app-widget)
- [Android: advanced widgets](https://developer.android.com/develop/ui/views/appwidgets/advanced)
- [FCM message priority](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-priority)
- [Doze and App Standby](https://developer.android.com/training/monitoring-device-state/doze-standby.html)
