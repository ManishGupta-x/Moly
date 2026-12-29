# Device runs

One row per run, misses included. A requested redraw is not a visible one: write down what was on the screen.

| Date | Build | Situation | Result |
|---|---|---|---|
| 2026-12-29 | early | Partner changes moment, app in background or killed, jobs forced | New pose within 4 s, but drawn by the one-time expiry job that was removed later. Repeated below |
| 2026-12-29 | early | Offline, moment ends, WorkManager job | **Miss.** Still on screen more than 2 min later, although the job was due. Replaced by an alarm (D16) |
| 2026-12-29 | middle | Offline, process killed, moment ends, alarm | Gone from both sizes within 10 s of its end. The window allows up to 10 min |
| 2026-12-29 | middle | Partner disconnects, process killed, clock +35 min, periodic job forced | Name, pictures and snapshot deleted. Two hearts shown |
| 2026-12-29 | middle | Tap on the widget: app in background, process killed, app closed | Opened the partner's postcard all three times |
| 2026-12-29 | middle | Emulator restarted | Widget still there and correct |
| 2026-12-29 | middle | Text size 200% | Status and time complete in both sizes. A 23-letter name is shortened |
| 2026-12-29 | middle, release | Release build (minified) | Starts and draws widgets. Not tested against a server, because it requires HTTPS |
| 2026-12-29 | **final** | Partner changes moment, process killed, clock +35 min, periodic job forced | New pose and time on both sizes within 6 s, in a process without Flutter |
| 2026-12-29 | **final** | Disconnect in flight mode, process killed, online again, clock +35 min, periodic job forced | Partner did not come back, although the server still had the pair. After opening the app the server had ended it too |

| 2026-12-29 | after final | **Motorola Edge 60 Pro, Android 17**, text 115%, server on the PC through wireless debugging | Sign-in by the owner, character, Explore with all its messages, back button, settings, delete page: nothing cut off. Pairing and widget not tried yet |

| 2026-12-29 | expansion, debug | Guest without an account, flight mode, Midnight theme, 200% text, landscape | Everything opens and nothing is cut off |
| 2026-12-29 | expansion, debug | New account, invite, pairing, preview look kept | Works. Saving the character without a nickname seemed to do nothing, fixed |
| 2026-12-29 | expansion, debug | Two wide widgets with different designs and a small one, added from the app | The phone's dialog shows the chosen design. All three appeared, and only then the app said so |
| 2026-12-29 | expansion, debug | Partner starts a meeting, app open | Headset pose, end time and "now" on all three |
| 2026-12-29 | expansion, debug | Age about 1, 2 and 3 min later, process killed for the last | "now", "2m ago", "3m". **Miss:** the small one said "now ago", because the launcher reuses the old view. Fixed, not run again yet |
| 2026-12-29 | expansion, debug | Moment ends, process killed, new widget | **Not seen:** the emulator was closed before. The alarm was set. While checking, a second alarm turned out to hold back this one, fixed |

All other runs: emulator, Android 16 (API 36), Pixel launcher. The app's colors, text and layout on an iPhone: only the welcome screen, on a simulated iPhone 17.

Not measured yet: how long an ordinary, unforced background refresh takes on a real phone.
