# Widgets: what is guaranteed and what is not

Neither Android nor iOS lets an app redraw a home-screen widget whenever it wants. Moly is built around that. Every widget shows a time, and no text in the app promises when an update arrives.

| | Guaranteed | Best effort |
|---|---|---|
| Both | A widget never shows a moment that had already ended **when it was drawn** | How soon a new moment appears |
| Both | After this phone disconnects or logs out, the partner's name and picture are deleted from it at once | How soon the *other* phone notices (its next refresh) |
| Both | An older answer never replaces a newer one | Taking an ended moment off the screen at the exact minute |
| Android | A redraw is requested right after the open app receives a change | Background refresh about every 30 to 60 minutes: it is requested every 30, and Android may hold a lone job for up to 31 more. Doze, battery saver and some manufacturers delay it, and a force-stopped app gets none |
| iOS | The timeline contains the end of the moment, so no refresh is needed to remove it | Reloads come from a daily budget, typically 40 to 70 for a widget people look at often |

"Free for a call" always prints its end time, so a late redraw still can't suggest that the window is open.

## How it works

```
Flutter app ──show(snapshot) + 6 pose pictures──► app-private store ──► widget
                                                       ▲
RefreshWorker / TimelineProvider ──GET /v1/widget/snapshot with a read-only token
```

- The widget never starts Flutter. The app draws the partner's six poses once per look and stores them as PNG files.
- The widget has its own token. It can read the snapshot and nothing else, lasts 30 days, and dies with the session. It is encrypted with an Android Keystore key, or kept in the iOS Keychain.
- Disconnecting also deletes the token on this phone. The server may not know yet, so the widget must not be able to ask.
- `epoch` rises whenever the pair or account is forgotten. A download that started earlier may no longer write, so a disconnect can't be undone by a slow answer.
- `404` means "not paired any more" and deletes the partner. `401` also deletes the token. Any other failure keeps the last picture with its time.
- "Hide on this phone" shows two hearts instead of the partner. It is local and doesn't stop sharing.

| | Android | iOS |
|---|---|---|
| Code | `mobile/android/app/src/main/kotlin/app/moly/moly/widget/` | `mobile/ios/MolyWidget/`, `mobile/ios/Shared/` |
| Sizes | 2×2 and 4×2, both resizable | small, medium, lock-screen rectangle |
| Font | System font. Glance can't use custom fonts | Baloo 2 |
| Status | **Verified on an Android 16 emulator** | **Written, never compiled.** See [ios-setup.md](ios-setup.md) |

## Push

There is no Firebase or Apple push account yet. The backend queues a hint for each change and marks it `PUSH_NOT_CONFIGURED`. Until then the app asks every 20 seconds while it is open, and widgets refresh about every 30 to 60 minutes. Push would make updates faster but not instant: normal-priority messages wait during Doze, and high priority is reserved for visible notifications, which Moly doesn't send for moments.

## Sources

- [WidgetKit: keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [Glance: manage and update](https://developer.android.com/develop/ui/compose/glance/glance-app-widget)
- [Android: advanced widgets](https://developer.android.com/develop/ui/views/appwidgets/advanced)
- [FCM message priority](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-priority)
- [Doze and App Standby](https://developer.android.com/training/monitoring-device-state/doze-standby.html)
