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

All runs above: emulator, Android 16 (API 36), Pixel launcher, unless they say otherwise.

## iPhone, 2026-12-30

Two simulated iPhones (17 and 18 Pro, iOS 27.0), debug build, paired with each other through a small practice server on the same Mac that follows the rules of `backend/`. Times come from that server's log, from photos of the Home Screen about twice a second, and from the log of iOS (`chronod`). **A simulator is not a phone:** a real one has a battery, a bad connection and a stricter daily budget.

| Situation | Result |
|---|---|
| Add the small and the wide widget by hand | Moly is in iOS's list, and the preview already shows the real partner |
| Partner shares, Moly open | In the app after 15 to 20 s (it asks every 20 s, so 0 to 20 s) |
| The widget while Moly is open | iOS puts redraws on hold, because nobody can see the widget. Redrawn 0.3 s after leaving Moly |
| Partner adds 15 min, changes name, hair and outfit, or pauses | Right on both widgets after leaving Moly. Paused looks like "No moment shared" |
| Moment ends, Moly closed | Gone 2 s after its end, without asking the server |
| Partner shares, Moly closed, no push | Both widgets asked by themselves 30.8 min later, 1 min after the time that iOS had planned |
| Tap on the widget, Moly closed | Opens the partner's postcard with fresh news, twice. The widget catches up too |
| Server can't be reached | The widget keeps its last picture, and the age goes on counting. The app says "Offline" and when it was last updated |
| Server is back, Moly open | The app noticed after 16 s |
| Another design chosen in Moly | **Miss:** nothing happened until "Add widget" was tapped, also for someone who had one already. Fixed: one tap on the design, seen on the widget |
| *Edit Widget* | Changes only that one. The names of the plans are in the list |
| *Hide on this phone* | Both show a heart at once, and come back at once |
| Partner disconnects, Moly closed | The widget that asked next deleted the partner within a second. **Miss:** the other widget kept showing the partner until Moly was opened. Fixed: both cleared, 4.0 and 4.5 s after the partner left, with a push |
| Session no longer valid | The app returns to the first page. After signing in, both widgets are back, each with its own design |
| Moly started about 20 times | **Miss, rare:** twice a widget was refused (401), because Moly renews its key at that moment. Once this wiped the widget, as if signed out. It came back within seconds. Fixed, with native tests. Too rare to be seen on the phones again |
| Look | The pill behind the age was wider than its words. Fixed |
| The age on two widgets while the Home Screen stays open | The wide one counts on. **The small one stops** at the age it had when the news came, and is right again as soon as the page is shown anew. Not caused by Moly's drawing: five other ways to write the time stopped too, and so did a small widget with nothing in it but Apple's own timer. Look at it on a real iPhone |

The same evening, **with quiet pushes** (`simctl push` instead of Apple). The server waits one second on purpose, so that several changes become one push:

| Situation | Without push | With push |
|---|---|---|
| Moly open | up to 20 s | 1.8 to 1.9 s, four times |
| Moly in the background | about 30 min | 2.1 s, four times |
| Moly fully closed | about 30 min | 4.6 s, because Moly has to start |

This shows that the way through the app works. It says nothing about Apple: on a real iPhone Apple decides when a push arrives, holds some back, and allows a few an hour. The simulator can't deliver a push to the widget itself (iOS 26 and later), but it did get an address for that from Apple.

## iPhone, 2026-12-31

The same two simulated iPhones, the practice server, and a third one for signing in.

| Situation | Result |
|---|---|
| Tap "Send a hug" on the wide widget, Moly in the background | Four times: sent at once, without opening Moly. Three times "Hug sent" stood there within a second. Once the widget only changed when the page was shown anew |
| The partner | The open app showed the hug within 8 s, the widgets asked 2 s after the tap, with a push |
| Nothing shared, tap "Say hi" | "Hi sent" within a second, "Alex says hi" in the open app of the other one 6 s later |
| The age on the small widget while the Home Screen stays open, again | Seen once: it stopped at "27 seconds ago", and a minute later **the line was empty.** "2 minutes ago" stood there when the page was shown anew |
| "Hug sent" runs out after ten minutes | Back to "Send a hug" by itself, on time, nobody touched the phone |
| The age on the wide widget while the Home Screen stays open | **It can stop as well,** like the small one's the day before: "8 minutes ago" after ten. It was right again when the page was shown anew. Written as a duration instead of a date it stopped too, and a planned redraw changed the button next to it but not this text, which iOS itself counts. **Look at it on a real iPhone first of all.** If it stops there too, the ages have to be drawn in advance, which is heavy: one redraw is about 450 KB |
| Share a moment | The durations and the button float together. All moments stay in sight above them, also while something is being shared, without scrolling |
| Paste a code: `246 802`, and a whole line of an email over a wrong code | All six boxes, and tried at once. **Miss:** a tap offered no "Paste" while a wrong code stood there. Fixed. On Android the menu would have stayed unseen, found by a test |

Not tried: the lock-screen widget, tinted and clear Home Screens, a restart of the phone, a real iPhone.

## Android, 2026-12-31

An emulated phone (Android 16, 1080 x 2400), debug build, the practice server, and a script as the second person. The first build since the iPhone's design was changed.

| Situation | Result |
|---|---|
| Signing up, the character, pairing with a code | As on the iPhone |
| Paste a whole line of the email into the boxes | One tap on them offers "Paste", all six are filled and tried at once |
| "I'm busy" for an hour, a hug to the partner, the page with all moments | As on the iPhone, all 17 in sight |
| Add the wide widget from Moly | The phone's own window shows it as chosen, and Moly says that it is there |
| The partner shares something new while Moly is open | The widget has it too, with the right pose for a moment that has none of its own |
| Errors in the phone's log | None |

The same evening, **with the iPhone's look** (D42), a wide and a small widget next to each other. For the paid designs, the states and the sizes of text, what the widget has stored was changed by hand:

| Situation | Result |
|---|---|
| All ten designs, both sizes | As on the iPhone. **Two misses, fixed:** notches in the bold letters, and the waving bear lay on "Hi!" |
| Tap "Send a hug" while Moly isn't running | On the server in a third of a second. The widget says "Hug sent", without opening Moly |
| The same without a connection | "Try again", and "Hug sent" after a second tap with the connection back |
| Nothing shared, a hug or a hi from the partner, hidden, less decoration, a name of 23 letters | Fine |
| "Show anniversary" off, for the wide one only | The days go, the small one stays as it was |
| Text at 130% and 200% | **Miss, fixed:** words were cut off. Now they get smaller first |
| A moment ends while Moly isn't running | Gone one second after its end, by itself. Android may take up to ten minutes for this |
| A hug from the partner while Moly isn't running | There as soon as the widget asked the server. Android didn't let the refresh of every half hour be started early, so its own timing was not seen |
| The widgets right after an update of Moly | Android's own loading circle for up to half a minute on the busy emulator, then as before |
| Pull the home page down, and up past its end | The room grows, hearts rise, two hearts meet. **Miss, fixed:** "Not feeling well" became too small to read while the two came closer, on an iPhone too |
| Android's own back gesture, from both edges | The page follows the finger. **Miss, fixed:** at first the page stayed, because the touch before the gesture let go of it |

Not tried: a real phone, phones before Android 16, resized widgets, a hug that arrives by push (there is none on Android yet).

Not measured yet: how long an ordinary, unforced background refresh takes on a **real** phone, Android or iPhone.
