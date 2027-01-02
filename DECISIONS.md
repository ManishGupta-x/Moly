# Decisions

Newest first. Each entry says what was decided, why, and when to look at it again.

**D63 · Plans are sold through RevenueCat (2027-01-02).** Asked for by the owner. Goes on from D30. Off everywhere: on the server with `MOLY_BILLING`, in the app without `--dart-define=MOLY_STORE_KEY`.
- *Why not straight with Apple and Google.* Each has its own receipts, messages and special cases for renewals, refunds and payments that fail. RevenueCat knows them all and answers in one way. It costs nothing up to $2,500 of sales in a month, then 1%. `Shop` stays as small as it was, so going without it later means writing two more of those.
- *The phone's word counts for nothing.* The store takes the payment, RevenueCat checks it, our server asks RevenueCat, and only then something opens. A message from RevenueCat is only a reason to ask as well, so a made-up one achieves nothing.
- *News can get lost.* So the server also asks by itself: after the end of each paid time, and once a day. While RevenueCat can't be reached nobody loses anything.
- *One purchase covers both*, as before. Only the one who pays is known to RevenueCat.
- *RevenueCat learns little:* the random id of an account, the purchases, and what any server sees of a phone. No name, no address, nothing about the partner, and no number that could tell the phone from others. It hears of a phone only when somebody with an account opens the page with the plans. Whoever deletes their account is deleted there too. The privacy policy has to name it before the first sale.
- *A new account keeps old purchases.* Whoever restores them in another account takes them along, and the old account loses them. The other way would leave people without what they pay for.
- *Purchases in Apple's sandbox count on the real server.* Apple's reviewers and everybody with TestFlight buy that way. So a tester gets plans for nothing, for a few days at a time, and Lifetime for good.
- *A month for a year, or a smaller plan,* is changed in the store ("Manage subscription"). Moly only sells what is more than somebody has.
- *Prices* come from the store of the phone. Before there is an account no price is shown next to a button that buys, because Moly doesn't ask RevenueCat about somebody it doesn't know.
- *What it costs:* `purchases_flutter`, in every build from here on. Nothing of it starts in a build without a key.
- *Tried* with RevenueCat's test store on the iPhone simulator and the Android 16 emulator: buying, calling it off, a payment that fails, moving from Plus to Pro, Lifetime, restoring, and a renewal that nobody had to do anything for. *Still to try with Apple's own test purchases:* money back for Lifetime, which the test store can't do, and "Manage subscription" on a real phone.

**D62 · An ad for Hearts, with Google's confirmation (2027-01-02).** Asked for by the owner. The fourth of five steps (D51). Off everywhere: on the server with `MOLY_ADS`, in the app with `--dart-define=MOLY_ADS=test` or `real`.
- *Only when somebody asks for one.* No banner, nothing between pages, nothing on Home or in a widget. Five Hearts for an ad, half an hour in between, three a day. The server says all three numbers, so they can change without a new app.
- *The app's word counts for nothing.* The server gives out an id, Google takes it along and sends it back in a message that it has signed, and that is when the Hearts are booked, once. Closed early means nothing earned and no pause.
- *Google learns little.* It hears of a phone only when that person taps on the button for the first time. Ads aren't chosen by what somebody did before, the phone's number for ads isn't asked for (Android) and nobody is asked to be tracked (iPhone). The id says nothing about the person, and the server forgets it after two days. What stays is a line in the history of their Hearts. *But Google's ads do see* the phone's address on the network and what kind of phone it is, and the privacy policy has to say so.
- *In Europe people are asked first,* in Google's own window, and can answer differently in the settings. That button exists only where there is a question.
- *Nobody taps on real ads to try them.* Google closes accounts for that. Every test build has Google's samples.
- *Rated for everybody or with a parent's advice* (PG), and Moly is for people from 16 on.
- *What it costs:* `google_mobile_ads`, the first library of somebody else's in the app that talks to the internet by itself. It is in every build from here on, also in one without ads, where nothing starts it.
- *Tried* with Google's samples on the iPhone simulator and the Android 16 emulator. Google's real confirmation can only arrive at the real server, so that step is checked when it goes live ("Ads" in `docs/deployment/README.md`). Its signature is tested with a key of our own, and its real list of keys was read.

**D61 · Android hears news at once, and shows notifications (2027-01-02).** Asked for by the owner. Settles what D10 and D58 left open for Android. Goes on from D49.
- *Through Google (Firebase Cloud Messaging),* because nothing else may wake a sleeping Android phone. It is free. It needs a Firebase project of the owner. A build without its `google-services.json`, and a phone without Google, work as before and show no switches for it.
- *Google learns as little as Apple* (D57, D58): "there is news", or "there is something to notify of". The phone fetches the rest, renews its widgets, and writes the notification itself, in the language chosen in Moly. Nothing for statistics is built in, and Google hears of a phone only once somebody is signed in.
- *Only what ends in a notification wakes a sleeping phone.* Google watches that, and slows down apps that wake phones for nothing. Quiet news comes at once while the phone is in use, and that is when somebody looks at a widget.
- *The same question and the same two switches* as on the iPhone. Before Android 13 a phone has no question of its own, so there the one in Moly is all. A locked phone that hides secrets says only that there is something.
- *Google's new kind of address* (the id of an installation) from the start. The older tokens are on their way out.
- *The widget asks less by itself* on a phone that is told: every 15 minutes instead of every one or two. After a day without any push it goes back, in case they have stopped for some reason.
- *No extra library on the server.* `FcmSender` signs one short text with the key and sends one short message, like `ApnsSender`.
- *Limits:* ten quiet pushes at once and then one every three minutes, because Google takes twenty, notifications included.
- *Measured* on the Android 16 emulator through Google's real servers: a notification after about 2 seconds with Moly closed, also in deep sleep, and a widget in about the same time while the phone is in use. Not tried on a real phone yet. Some makers stop apps that were swiped away, and then nothing arrives until Moly is opened.

**D60 · The iPhone's full range of colors, and an icon that stands out (2027-01-02).** Asked for by the owner: on the Mac the pink was right, on the phone everything looked faded. Goes on from D27.
- *Why it looked faded.* The Mac's display was still set to Generic RGB, and the simulator reads the app's colors as P3. Both make them stronger than an iPhone does, which shows ordinary colors (sRGB) as they are. A button that the iPhone showed as EA376F (in P3) was FB005B on the Mac.
- *What changed.* An iPhone's screen can show more than ordinary colors, and Flutter draws in that range (Display P3) on a real iPhone anyway. Nothing of Moly used it. Now buttons, hearts, the ground of every page and all plain widgets do (`Vivid` in `vivid.dart`). Their numbers are what the owner saw, with a little more pink, because the buttons turned red on the way. All twelve themes went along: `theme.json` stays as it was, and `generate.mjs` makes the stronger colors from it.
- *Words* only exist in the ordinary range in Flutter, and so do the signs of an `Icon`. Hearts are painted instead (`VividIcon`). On the stronger ground of Blush the red words became a little darker, #A2003E, so that they keep a contrast of 4.5.
- *Pictures* say themselves that they are P3. Rooms, drawings and widgets go half of the way to what the owner saw: all of it would cost a room its details. People and their clothes stay as they are, because skin would turn orange.
- *The icon* keeps its drawing: the same heart, much stronger and 4% larger. The opening and the heart in the app go with it. Its ground was strong pink too at first (1.0.7). That was too much for the owner, who chose a ground from white to a soft pink, on which the heart stands out even more.
- *The tutorial's pages with phones are bright now*, like the store pictures. The pink screens disappeared on the stronger ground.
- *Android* shows the nearest ordinary colors, which are stronger than before too. Its icon has the same numbers as ordinary colors.
- *A simulator can't show any of this.* Flutter leaves the full range out there. To judge a color, look at a real iPhone.

**D59 · The tutorial looks like the store pictures (2027-01-02).** Asked for by the owner. Changes D45.
- *A soft pink Home Screen* in all iPhone pictures instead of Apple's brown one, and only a few apps on it.
- *A boy and a girl, always.* The first page used to show the two who were looking, and some couples chose the same character. Now it is the same pair as in every other picture there, Mia and Leo. Everywhere else people still see themselves.
- *Two phones on the page about the widget.* Hers shows him, and his shows her, so that it is clear at a glance who sees whom. Android keeps its one phone.
- *To take them again:* an iPhone 17 simulator with the store couple, the wallpaper *Colour ► pink ► Solid* from the Lock Screen's gallery, and the status bar at 9:41.

**D58 · Notifications that can be seen, for who wants them (2027-01-02).** Asked for by the owner, for the iPhone first. Settles what D31 left open.
- *Only what was meant for the partner:* "I miss you", "I need a hug", "Thinking of you", "I love you", "Free for a call?", "Not feeling well", and everything that is sent back. "I'm busy" and the other moments of a day stay quiet, and so does a goodbye. The plan's rule holds: a routine change never causes a visible alert.
- *Two yeses.* Moly asks once, on Home, with a picture of what would come. Only after that the phone asks its own question, because it does so a single time. The settings have a switch, and lead to the phone's when that said no.
- *"Something new for you" is all it says,* unless "Show what it says" is on. Then it names the partner, says their words and shows their face. Whoever hides the partner on this phone gets the first kind.
- *Apple still learns nothing.* The server sends the same sentence every time. A small part of Moly on the phone asks the server what it is and writes the words. The widget gets the news on the way, which makes it far quicker too.
- *Not a pile of them.* A new one takes the place of the last, five at once at most, then one a minute. One that isn't true any more isn't sent.
- *A tap leads to what it was about:* a moment to the partner, a hug to Home, where it is shown.
- *Android* has them since D61.

**D57 · The server tells iPhones about news (2027-01-02).** Asked for by the owner. The part that D31 left open, now that there is an Apple Developer account.
- *Two addresses, the widget's first.* From iOS 26 on a widget has its own, which also works after Moly was swiped away. The app's comes second: by then the widget has fetched the news, so nothing is drawn twice. On an older iPhone there is only the app's.
- *Not more than Apple wants.* The app is told up to three times at once, then every 20 minutes; the widget five times, then every 10. Apple names a number only for the app, "two or three an hour". What comes in between isn't lost: it waits and is told together.
- *Nobody waits for Apple.* A hint is claimed, sent without a lock, and then ticked off. Before, somebody's next moment would have waited for a slow answer. News that arrives meanwhile is told as well.
- *Without a key nothing changes,* and half a setting stops the new version, so that an update goes back by itself instead of running without pushes unnoticed. No library: Java speaks HTTP/2 and signs by itself.
- *Still never real time.* Apple promises no time, so the refresh every 30 minutes stays. *Revisit* the numbers after a week on real iPhones.

**D56 · iPhone only (2027-01-01).** Asked for by the owner, before the first release, because Apple doesn't let an app drop the iPad later. Adding it is always possible.
- *The app and its widget are made for the iPhone.* On an iPad they can still be installed, in the small iPhone window that Apple gives such apps, and no iPad pictures are needed in the store.
- *Why not both:* Moly runs on an iPad, but the room is cut off at the top and the speech bubbles are missing. *Revisit when people ask for it.*

**D55 · One bar for every tab, and the shop on one page (2027-01-01).** Asked for by the owner. Only where there are Hearts.
- *What someone has stands on the right of every tab,* the settings on the left. Both are 40 high and end where the cards below them do. Without Hearts the settings stay on the right, as before.
- *The shop is one long page.* Avatars, Extras and Hearts are places on it: a tap scrolls there, and the choice follows when the page is scrolled by hand. The ways to more Hearts are the same part there and on "Get Hearts".
- *Watching an ad can be seen again, and says "Soon",* like the packs, until there is a contract with somebody who shows ads.
- *A short message stands right above the bar with the tabs,* 12 away from it, on every tab and phone. The page tells how high the bar is, so no screen has to guess.
- *"Save 20%" hops every few seconds* with a light passing over it, until the year is chosen. It keeps still where the phone asks for less motion.

**D54 · Hearts are collected by hand, with a sound (2027-01-01).** Asked for by the owner. Replaces two things in D51 and D52: nothing is booked any more just because Moly was opened, and "Buy Hearts" may be seen. Still off everywhere.
- *Something waits until it is tapped.* Today's visit, and every achievement that was reached. `GET /v1/hearts` says what waits, `POST /v1/hearts/check-in` collects the day, `POST /v1/hearts/collect` an achievement. An achievement waits forever. A day that isn't collected is a missed one.
- *The streak comes up once a day,* on Home, when today still waits. It never covers another page, closes with a tap, and leaves by itself once the day is collected. Whoever closes it finds the day on Home, on the streak page and behind the balance, which has a small dot as long as something waits.
- *Kind, also when it is fun.* No reminder from outside the app, no countdown, and no word about what was lost: someone who comes back reads "Welcome back". "My streak on Home" switches the greeting off too, and "Sounds" the sounds.
- *Three sounds of our own:* one for an ordinary day, one for a whole week and for unlocking, and one only for achievements. They are made out of sine waves by `design-system/scripts/make_sounds.py`, so nobody else has rights to them. They are played by a few lines of native code instead of another package: as system sounds on the iPhone and with a sound pool on Android, so they mix with music, and a silent phone stays silent. Nothing is heard before the server has said yes.
- *Buy Hearts* stands on the page "Get Hearts" and on everything that costs more than someone has, above the free ways. Until the stores know the packs they say "Soon", without a price, because only a store knows that.

**D53 · Avatars to unlock and wear: Berry Bunny and Cocoa Bear (2027-01-01).** The third of five steps (D51). Still off everywhere.
- *An avatar is worn over a character.* It is one more choice in a look, `avatar`, and only there while it is worn. Taken off, the character is as it was. An app that doesn't know an avatar draws the character below it, and looks without one keep their pictures on every widget.
- *Skin and hair stay one's own.* All 16 poses of an avatar have the same two layers as the other characters, also in the shop, where people see themselves in it. Clothes come with the avatar, so the character page hides the outfits, and the plans page shows them without it.
- *The entry that takes the Hearts is what says that it is owned.* There is no second list that could disagree. It is paid once, by the price that was shown, and never below zero.
- *The server refuses an avatar that isn't owned*, the partner's too: seeing it is not owning it. What was unlocked stays someone's own when two people separate, and while Hearts are switched off.
- *Only what is drawn in every pose can be unlocked.* Moonbeam, Tulip Days, the bow and the earmuffs say "Opens soon".
- *A widget shows the partner as before until Moly is opened once.* Its pictures are drawn by the app, as for every other change of a look.
- The pictures are made by `design-system/scripts/cut_avatars.py`. It finds skin and hair by color and by their dark outlines.

**D52 · The real wallet: coming by, the streak and achievements (2027-01-01).** The second of five steps (D51). Still off everywhere: on the server with `MOLY_HEARTS`, in the app with `--dart-define=MOLY_HEARTS=server`. Unlocking, packs and ads don't exist yet, and the app says so or leaves them out.
- *The server decides the day, the amount and the balance.* The app only says "I'm here" and in which time zone. The date can only move on, so a clock or a zone that is moved back and forth gains nothing worth having. Whoever flies across the date line keeps the streak.
- *Nothing counts twice.* One row per person is locked while it changes, every plus is an entry that the database accepts once, and entries are only ever added to. The balance is their sum, which the tests check after every case.
- *A visit is Moly in front of somebody.* Not a widget, not a push, also when a push starts the app behind a dark screen.
- *A kind of moment counts once a day*, and a hug too. So "Send a hug on 3 days", or people would flood each other for Hearts.
- *Little is kept.* Three numbers per person, which stop at the goal of their achievement. Which kinds counted today is forgotten a day later, and at once when two people separate. While the switch is off nothing is kept at all.
- *Before it is switched on for real people:* the README and Plan.md say "no streaks", and the privacy policy has to name the wallet: balance and history until the account is erased, the time zone and the day of the last visit, and how many moments, good nights and hugs count towards an achievement.

**D51 · Hearts, first as pages with made-up data (2027-01-01).** Asked for by the owner, with designs: Hearts to earn by coming by, for achievements, for an ad now and then or for money, and a shop for avatars and extras. This is the first of five steps.
- *Off by default.* Only a build with `--dart-define=MOLY_HEARTS=sample` has them. Without it there is no tab, no page and no streak, and what Moly promises (no streaks, no ads) stays true. Those texts have to change before Hearts go out.
- *Made up.* The wallet lives in the app's memory and begins again with every start. No server, no ad, no payment. Wearing an avatar changes nothing on Home: that needs its other 15 poses.
- *Kind.* The streak is private, can be hidden in the settings, and a missed day takes nothing away. Too few Hearts leads to the free ways, never to a purchase. Nothing is random and nothing runs out.
- *Extras*, not "skins": Moly already calls the color of someone's face that.
- *Plans and Hearts never sell the same thing.* Plans open themes, rooms, postcards, fabrics and widget designs. Hearts open avatars and extras.

**D50 · The version rises with every push (2027-01-01).** Asked for by the owner, so that a phone shows which build it has (Settings, at the end). `1.0.7`: the last number is also the build number, for Android, the iPhone and their widgets. Before a push: `dart run tool/raise_version.dart` in `mobile/`. Apple allows only whole numbers between the dots, so it isn't one long decimal.

**D49 · Android's widget asks often while the phone is in use (2026-12-31).** The owner tried it on a real phone and waited for news in vain: half an hour, and often an hour, is not what a widget of two people is for.
- *An alarm that doesn't wake the phone,* like the one in D16, one minute after the last. While the phone sleeps it waits and costs nothing. When somebody picks the phone up it is overdue and comes at once, and that is when somebody looks.
- *Measured* on the Android 16 emulator with Moly closed: news after 62 and 110 seconds with the home screen in front, and 25 seconds after picking up a phone that had slept for a minute.
- *Android wants a window* for such alarms. Ten minutes are the rule, but for one that is due sooner it accepts three quarters of the time until then. With ten it came minutes late.
- *Only when there is news* the widget is painted again. The refresh of every half hour stays as a net below it.
- *Push is still the better way* (D10): within seconds, and without asking. Since D61 phones that are told ask much less.

**D48 · Moments of one's own, and playing a game (2026-12-31).** Asked for by the owner: a name that people choose, with a picture or an emoji, that can be put on Home.
- *Shared like any other moment.* The kind is `OWN`, and it alone comes with `title` and `sign`. The server keeps both only while the moment lasts, in the same row, so nothing of it stays behind. V13 lets the database store it, behind the same switch as the other new moments (D23). An older app shows it as "Sharing a moment".
- *The list stays on the phone,* like the shortcuts, twenty at most. The partner only gets what is shared.
- *`sign` is the name of a drawing or one emoji.* Both sides check it with the same rule, so nobody can smuggle in a text or a path. The names of drawings may not change any more, because somebody may have chosen them.
- *Seventeen letters,* or half as many in Chinese, Japanese and Korean: what the narrowest widget can show without cutting it off.
- *With a drawing the character sits like that moment.* With an emoji it sits as usual, since nobody can tell what it means.
- *Words of people's own* are only seen by their partner, like the nickname. Who doesn't want them can disconnect.
- *Playing a game:* an hour, always with an end. The controller has features of the usual ones, but plain dots for buttons, because the signs on real ones are trademarks. The pose is put together from three others: the hands of the break, the eyes of the phone and the chest of deep focus.

**D47 · Fourteen languages (2026-12-31).** Asked for by the owner, because Moly goes out into the world: English, Spanish, Portuguese, French, German, Italian, Turkish, Russian, Indonesian, Hindi, Arabic, Chinese, Japanese and Korean.
- *Where:* Settings, "Language". By itself Moly follows the phone. Android 13 and iPhones offer the same choice in their own settings.
- *One source:* `mobile/lib/core/localization/app_*.arb`. The widgets' words come from there too, with `dart run tool/widget_words.dart` in `mobile/`. A test fails when that was forgotten, when a text is missing, or when a page doesn't fit on the smallest phone in any language.
- *Nobody's gender is assumed.* The wording avoids it where a language would show it.
- *Arabic* goes from right to left. The room, the widgets, the name Moly and codes keep their sides, so that each name stands below its own character.
- *Not translated:* the terms and the privacy policy, as the owner decided, the pictures in the guide, and the emails with the code.
- *Last of all.* While features are still being added, new texts may be in English only, and the tests with the tag `languages` are left out. Before a launch they are translated and tested again, as the owner decided.
- *Not checked yet* by people who speak these languages. That comes before a launch in their countries.

**D46 · Characters that breathe (2026-12-31).** Asked for by the owner: smoother character animations.
- *The drawings stay the same.* Each one is laid over a fine grid that bends a little (`liveliness.dart`): the feet stay, the head goes furthest and follows a moment later. Every pose has its own calm or lively way. When a mood changes, or at a touch, there is a small spring.
- *One small thing of its own* where the drawing offers it: a hand waves, a heart beats, a phone rings, a pencil writes, arms ask for a hug. Where these are is written down per drawing, so new artwork needs new numbers. Without them the whole figure still moves.
- *Eating* has a drawing of its own: the break pose with `assets/source/eating-bowl.svg` over the mug, behind the hands, and cut out of the colour layers.
- *Only where it can be seen.* Large characters on the page in sight. Not in small pictures, not on widgets, and not for someone who asked their phone for less motion.

**D45 · A short guide for someone new (2026-12-31).** Asked for by the owner: a tutorial with "Skip", and pictures that show step by step how the widget gets onto the phone.
- *Once, before home.* Whoever begins signed out on this phone gets it when they first reach home, as a guest or with a partner. People who already use Moly don't. Finished or skipped, it is over for good, also after signing out. The phone remembers it, no server is asked.
- *Real pictures.* Screenshots of an iPhone (iOS 27) and an Android phone (16), with a frame around what to tap. Each step shows only the part of the phone where the finger goes, large enough to recognise it. The camera is drawn on top, because no screenshot has it. Each phone shows only its own: five steps on an iPhone, two on Android, where Moly itself asks the phone. When a system looks different one day, the pictures `guide_*.webp` have to be taken again.
- *Later on* it is in the settings. "Add widget" on an iPhone opens the steps, because no app may place a widget there. The Widgets page shows them next to each other in place of a list.

**D44 · Travelling (2026-12-31).** Asked for by the owner, next to "On my way": that one is the way to each other, this one is a trip. A small aeroplane with a face, usually four hours, always with an end. V12 lets the database store it, behind the same switch as the other new moments. An app or a widget from before shows it as "Sharing a moment". The characters wave with their bag, as for "On my way".

**D43 · Android moves like the iPhone (2026-12-31).** Asked for by the owner, who missed the hearts at both ends of the home page.
- *Pages go a little past their ends* on every phone (`MolyScrolling`). Android only stretches what is there, so nothing that waits past the end could be seen: the room that grows, the rising hearts, the two that meet at the bottom.
- *A swipe goes back* from anywhere on a page, and the page follows the finger. Before, Android was left to itself. Its own gesture from both edges moves the page in the same way, on Android 14 and later. It begins as a touch that Android then takes away from the app, so that touch no longer counts (`_androids` in `swipe_back.dart`).
- *What the two say* keeps its size while they come closer. The bubbles move to their sides instead of getting smaller.
- *Widgets on the home screen* are shown as pictures of themselves instead of names on white chips. A tap changes one.
- *The version* stands at the end of the settings, and a test keeps it equal to `pubspec.yaml`.

**D42 · The Android widget is painted, and looks like the iPhone's (2026-12-31).** The owner asked for everything the iPhone widget has: the bubble, the drawings, the days, a button that sends a hug or a hi, and what the partner sent.
- A home screen shows only the phone's own letters in an app's text (D14), so Moly paints the whole card with Baloo 2 into one picture (`CardPainter.kt`), with the numbers of `WidgetCard.swift`. Two things lie on top of it because a picture can't do them: the age, which the home screen counts itself (D21) and which therefore keeps the phone's own letters, and the button.
- What D14 was afraid of: the text follows the size a person has set, gets smaller before a word is cut off, and one sentence on the card reads everything aloud.
- Baloo's bold letters are made of overlapping parts, and Android leaves notches where they meet. Every word is merged into one shape before it is painted.
- The button works without opening Moly, once the server has told the widget itself that it may (`canSend`). So the widget asks right after Moly has shown it something new. It says "Hug sent" only after the server's answer, and "Try again" for a minute without one.
- The app draws one preview for both phones. The old Android one, its thin heart and the line under the name in Moonlight are gone, and so is `divider` in the catalog.

**D41 · The app waits 30 seconds for an emailed code (2026-12-31).** The server answers only after the mail server took the email, and its own mail steps may take five seconds each. The app gave up after eight and said "You seem to be offline", which was wrong.

- *Only for the two steps that send an email:* signing in, and deleting the account. Everything else still has eight seconds, and so has finding the server at all: a phone without a connection hears it as soon as before.
- *After 30 seconds* it says "This is taking longer than usual, check your email" and goes on to the boxes for the code. The email is most likely on its way, and asking again would make its code useless.

**D40 · "Send Sam some love" instead of "Reply" (2026-12-31).** The owner read "Reply to Sam" as the way into a chat, and there is none. The button also stood in the middle of the home page.

- *It stands below "Share a moment"* now, with a heart, and says the same whether or not the partner shares something.
- *The partner's page* has the postcard, what they share in the same low card as on Home, and four drawings that are sent with one tap. Before it had one big button and three small ones of different heights. The postcard has soft corners and Moly's own heart.
- *"Hi" takes the place of "Busy now"* there, because being busy is no love. Someone who is free for a call can still be told so. A server that doesn't know "Hi" gets the old four.
- *Kiss, hug, "miss you too" and the phone* are drawn like the moments.

**D39 · The days on a widget are a choice, and nothing vanishes suddenly (2026-12-31).** Three wishes of the owner.

- *"Show anniversary"* stands below "Show nickname" for the iPhone's wide widget, in Moly and under *Edit Widget*. It is on by default, and only there once the day is known. What a widget doesn't show, it doesn't read aloud either.
- *An ended moment closes softly* (`SoftRoom`): it fades, the room closes, and the page glides up. The bubble above the head fades too. With "Reduce Motion" all of it changes at once.
- *Messages* are a small light card like the tab bar, no longer a dark block, with a sign for done, to know, or gone wrong. "Moment ended" says enough.

**D38 · Six more moments (2026-12-31).** Chosen by the owner from a list: Thinking of you, Love you, Eating, Working out, Watching a show, Not feeling well. V11 lets the database store them.

- *The same switch as the last six* (`MOLY_NEW_MOMENTS`, D23): no released app knows either of them.
- *Eating, Working out and Watching a show have an end,* so they ask for how long (D36). The other three are shared with one tap and last four hours.
- *No poses of their own yet.* The characters borrow a fitting one: hugging a heart, holding a cup, a bag or a phone, or open arms. `Pose.of` in Dart decides, and both widgets follow the same list.
- *Five in a row* on the page with all moments, so that all 17 are in sight at once. Home still shows eight, and which ones is chosen under Personalize.

**D37 · Every moment has a face (2026-12-31).** The owner found the laptop, the headset, the notebook and the headphones plain next to the hearts and the hugging bears. Now those two bears do these things themselves: one in a meeting, one reading, one listening. Busy is a brown briefcase after the owner's picture, and says "I'm busy". The sun, the bag and the cup have a face too. They are drawn by `design-system/scripts/draw_moments.py`, in the lines and colours of the hugging bears, so another moment can follow without buying a picture.

**D36 · What has an end asks for how long, and says until when (2026-12-31).** The owner couldn't tell whether the clock meant "until then", and couldn't choose half an hour. Now one window asks "For how long?" with 15 minutes to 2 hours, and says below what that means: "Until 1:52 PM". Tapping that line is the way to an exact time.

- *It comes before sharing,* for Busy, a meeting, studying, focus, a call, being on the way and a break: the other one plans around their end. The usual length is chosen already, so it is one tap more. Everything else is still shared with one tap.
- *Tapping what already runs* moves its end instead of starting it anew.
- *Busy starts with one hour,* no longer two. A length someone has set as their own usual one stays.

**D35 · What I share is one low line (2026-12-31).** The owner found the card on the home page big and not nice. It has the drawing, the name with the time left, "+15m" and a cross. Tapping the time asks for how long (D36), so "Change end time" needs no button. "Until 2:40 PM" stands above it under "You" already. Every part is still at least 48 points high to the finger, and has its full words for a screen reader. On the smallest phones, and with large text, the two buttons go below.

**D34 · The wide iPhone widget is a soft chat, and can send a hug (2026-12-31).** After the owner's pictures, in two rounds. The first was a white bubble with a filled button, which the owner took back the same day. The second is the box of D32 with a small tail towards the character, a pale "Send a hug" below it, and the days with a tiny calendar in a corner. The scene shines through both.

- *The hug is the gesture that Moly already had.* It lasts four hours, never changes what the sender is doing, and is sent without opening Moly.
- *"Say hi"* takes the hug's place while nobody has shared anything, with a bear that waves, and next to it a sleeping letter says "No moments yet". It is a small gesture of its own (`HI`, V10), only sent from the widget so far. The app shows one that arrives, and offers it nowhere yet, because older servers would refuse it.
- *Moonlight has a layout of its own,* after a third picture: the days stand next to the name, the button is large and pink, and the cat lies in front of the character, clear of the words. The pink button is on every dark scene. The letter and the bear are cut from that picture.
- *The widget's key can now do two things* instead of one (D7): read the snapshot, and send a hug or a hi to the partner of this pair, at most as often as the app may write. If it leaked, someone could read one snapshot and send those. No other gesture, no moment and no setting can be changed with it.
- *The button only says what happened.* "Hug sent" stands there for ten minutes after the server has confirmed it, "Try again" for a minute if it hasn't. After a lost answer the widget asks once more with the same key, so one tap is never two hugs.
- *A hug that arrives is shown too,* for an hour or until a newer moment: "A hug for you!". So are the other gestures. Otherwise nobody would see it without opening Moly.
- *Without the server's help* (an older one, or while sharing is paused) the button looks the same, and a tap opens the partner's page, where a hug can be sent as before. The snapshot's `canHug` decides.
- *The small widget* has no button: there is no room for one that can be hit safely. A tap opens Moly.
- *The small widget is calmer* (2026-12-31). The owner found the days cluttered there, so they are gone from it, and stay on the wide one and in the app. The name stands above the head instead of on it, the bubble is lower and as soft as the wide one, and below what the partner says is one line: until when, or else how long ago. A moment with an end goes away by itself, so its age says little there. The wide widget keeps both.

**D33 · Time together, after all (2026-12-30).** Asked for by the owner, with a picture. This overrules that part of D15. The shop, gifts and the "Online" dot stay out.

- *One day for both.* It belongs to the couple, not to a person. Either of them can enter, change or remove it, and disconnecting erases it. Nobody has to: until then Home only offers it.
- *How it is counted:* days in the first year ("268d"), then full years and the days since the last anniversary ("2y 2d"). Who began on a 29 February has it on 1 March in the years between. Dart and Swift have the same list of examples in their tests.
- *A calendar day without a time zone,* so both mean the same one. Each phone counts by its own midnight, and the iPhone widget has the next day ready before it begins.
- *Never a streak.* It counts from a day, not from what people do in Moly, so nothing can be missed or broken.
- *Older servers* don't mention the day, and then the app doesn't offer it. Older apps ignore it. The database only gets one more column (V9).
- *A sign, not a sentence.* The owner found "Together for" too much text. On Home a tiny heart with "2y 2d" stands in the middle above the two heads, without a box around it, and fades when they move closer together. In the corner across from the settings, and between the two bodies, the owner liked it less. On the day itself it is a cake. People who listen still hear whole sentences.
- *Asked for in words* (2026-12-31): before anyone has entered the day, a small button between the two says "+ Add anniversary", and the window asks "When did you meet?". A heart with a plus alone, across from the settings, was not understood. A preview has no such button, because the way to a real partner comes first there.
- *Android's* widget doesn't show it yet, and neither does its preview in the app.

**D32 · A full widget, without inventing anything (2026-12-30).** After the owner's picture. Every design shows a large name, a bubble with the drawing of the moment and what the partner says ("I miss you…"), a second line, and how long ago it was. Moonlight has the picture's list next to a line.

- *Left out:* the "Online" dot of the picture (D15: no last seen). The time stands there instead.
- *Moonlight* had a list with a line beside it, as in the owner's picture. The owner found the line disturbing, and since D34 it has the same bubble as every other design.
- *Later the same day:* one box instead of a bubble and a pill, and no second line such as "Send one?" any more. Only "No moment yet" still has one.
- *No word is ever cut off* (2026-12-31). Long ones become smaller, down to three fifths. The preview in the app used to cut them off where the real widget didn't. What the partner says has no dots at the end any more ("I miss you"), because they looked cut off too. Tests go through every design, moment and size.
- *"Less decoration"* keeps the old, quiet widget.
- *Android* still draws the old one, and so does its preview in the app: its code can't be built on the owner's Mac yet.

**D31 · Pushes are quiet (2026-12-30).** Asked for by the owner: the widget should hear about news soon.

- *No banner, no sound, no question for permission.* The plan wants no visible alerts. A push says "there is news" and nothing about whom or what, so Apple learns nothing either. *Still open: whether some moments, like "Missing you", should be allowed to show a notification. Only that is meant to arrive at once.*
- *Two addresses on an iPhone:* the app's, and from iOS 26 on the widget's own, which also works after Moly was swiped away. Both go to the server with the app's key, because the widget's key can't change anything there (D7).
- *Never real time.* Apple limits both kinds and promises no time. The refresh every 30 minutes stays, and so does asking every 20 seconds in the open app.
- *Not done:* the sender on the server, which needs a paid Apple Developer account, and Android, which needs Firebase.

**D30 · Plans are called Free, Plus, Pro and Lifetime (2026-12-30).** Asked for by the owner, in place of Fond, Smitten, Devoted and Evermore: these say by themselves which one holds more, and which one is paid once.

- *The same names inside* since 2027-01-02: `free`, `plus`, `pro`, `lifetime`. The ids used to stay `fond`, `smitten`, `devoted` and `evermore`. The owner saw them while setting up the shop and didn't want them, and the names of products in a store can never be changed later.
- *Prices* are shown before anything is on sale: ₹99 a month or ₹949 a year for Plus, ₹179 or ₹1,699 for Pro, ₹4,999 once for Lifetime. The test shop has the same ones, and the page says that they may change. *Still open: the owner's yes to the amounts.*
- *A year* is 20% off twelve months, as the owner asked, rounded to a price that ends in 99 or 49. The app works out "Save 20%" from the prices it shows, so it stays true when a shop has other ones. In front of a year's price stands what twelve single months cost, crossed out. That is a price anyone can really pay, not a made-up one.
- *Once a shop is connected*, only its own prices show, in the buyer's currency. A planned price never stands next to a button that buys.

**D29 · Moly never guesses who someone's partner is (2026-12-30).** Any two characters can be a couple. A real partner looks the way they chose, and neither the app nor the server knows a gender. The preview used to give everyone the character they hadn't picked. Now its partner stays the same whoever someone is, and can be chosen on the page for characters. *Still open: the picture of the couple on the first screen and while signing up shows one pair only.*

**D28 · Signing up has three steps: address, code, name (2026-12-30).** The owner's design, with a heart on a line that goes from step to step. The server creates an account from a name and a character together, so the name is saved with a character to start from: the one from the preview, or the standard one. The page for characters opens right after, once. Whoever has an account is in after two steps. The arrow on the last step logs out, because the code is used up.

**D27 · Rosy buttons instead of red (2026-12-30).** The owner's design. It holds for the themes that were red by day: Blush, Rose Garden and Cherry Blossom. All others keep their color, and so does an own accent.

- *Main buttons* go from #FF116E to #F2005E. White on that has a contrast of 3.8 to 4.2, which is enough only for large, bold words (WCAG). So their words are 19 points and bold, and a test makes sure of it.
- *Small white words* (switches, chips, badges) stand on a deeper rose, #E20050, with more than 4.5.
- *Much stronger since 2026-12-31.* The first pink was #E76183 to #D54C73. The owner saw a stronger one and wanted it: the iPhone simulator reads the app's colors as P3, and the Mac's display was set to Generic RGB. Computed back through both, that is the pink above. The hearts, the red words, the welcome pages and the hearts and buttons on widgets went the same way, and so did what lies behind everything in Blush. There the background and the red words stop a little earlier, so that the words keep a contrast of 4.5. The room of Blush and all small drawings followed after the owner had seen both next to each other: `strong` in `build_art.py` is the same conversion. This first time a browser ran it, because there was no Pillow on that Mac. The characters followed on the same day, with their hair and clothes, the fabrics and the couple on the first page. The app multiplies grey layers by colors, so layers and colors were both converted, which comes within 3 to 7 of 255 steps of converting the finished picture. *The four deeper skin tones went only half of the way:* all of it would have turned brown skin orange. Widgets that are already placed get the new pictures the next time Moly is opened (`_drawn` in `widget_bridge.dart`). So did all ten widget paintings, and the plain colors of widgets in all twelve themes: `strong` in `generate.mjs` makes them from `theme.json`, which stays as it was. On the paintings in their own colors all words keep at least 4.8 (4.5 is needed). The other rooms and the app icon are as they were.
- Compare colors in screenshots or on a real phone, never in the windows of the two simulators.
- *Words and lines* in Blush are raspberry instead of red. `theme.json` still holds the old red. `app_theme.dart` replaces it, and the native widgets never used it.

**D26 · One tick for the terms, none for the privacy policy (2026-12-30).** Asked for by the owner, by the rules of the EU and of Apple.

- *The box* is never ticked in advance (GDPR, recital 32) and covers only the terms and the age. No code is sent before it is ticked. Signing in creates an account for an unknown address too, so the box is on that page as well. An unfinished account from before is asked when its name is saved, and can go back or be deleted instead.
- *The privacy policy* is linked where the email address is asked for. People have to be told (Article 13), but what Moly stores is needed for the service or its safety, so there is no consent to ask for. A tick for it would suggest a choice that doesn't exist.
- *16 years* is the age at which someone can decide alone in every EU country (Article 8). *Revisit with a lawyer: other countries, such as India, may ask for more.*
- *Both texts* are in the app, in Settings and on the plans page, and can be saved. The terms contain Apple's minimum terms for an own licence agreement. The privacy policy follows what the server really does, so a change to `Housekeeping` or the backups means a change there.

**D25 · The app uses the phone's own font, and Home follows a new design (2026-12-30).** The owner's designs for the first screen and for Home use Apple's font. Only the name Moly, the buttons (asked for later the same day) and the widgets on iPhone keep Baloo 2, which replaces "Baloo 2 throughout the app" in Plan.md. On Android the font is Roboto. The same designs brought the gradient behind every page, the name in the middle, the floating tabs and four shortcuts. Where D15 describes the look of Home, this is newer. D18 still holds: Home says that Juno is a preview and that nothing is sent, now in one line there instead of on every tab.

**D24 · The iPhone widget needs iOS 17, the app still runs on iOS 15 (2026-12-29).** From iOS 17 on, every widget can have its own look under *Edit Widget*. Supporting older versions would mean a second widget with other rules. *Revisit if people with iOS 15 or 16 ask for it.*

**D23 · New kinds of moments stay switched off on a server until every phone knows them (2026-12-29).** `MOLY_NEW_MOMENTS` is off by default. The app offers only what the server's answer lists, and an older app or widget shows an unknown kind as "Sharing a moment". The database accepts the new kinds before the switch is on, so going back stays possible. See "Going back" in [docs/deployment](docs/deployment/README.md#going-back).

**D22 · No real shop yet (2026-12-29).** The server grants plans, the app never does. What exists is a sandbox shop for development that refuses to start on the production server. Google Play and the App Store plug in behind the same interface, once the owner has approved prices and created the products. Plan names and prices in the brief are proposals. A plan bought by one person covers both while they are paired, and never pairing, moments, replies, privacy, or a widget as such.

**D21 · A widget's age is counted by the phone, not by Moly (2026-12-29).** The brief asks for "2 mins ago" that stays right while the app is closed, without exact alarms or a job every minute.

- *Android:* the system's own `DateTimeView` inside the widget. It says "now", then "2m", and Moly adds "ago". It isn't part of the public SDK, so each phone proves once that it can show one. Otherwise the widget says "Shared 4:00 PM", which is just as true. The view follows the clock's minutes and can lag by up to one.
- *iPhone:* SwiftUI's relative date.
- *Rejected:* a text that Moly writes itself (wrong as soon as it freezes), and `Chronometer` ("02:34 ago", restless).

**D20 · One catalog decides what exists and which plan includes it (2026-12-29).** `contracts/catalog.json` feeds the app, the server and both widgets through the same generator as the theme. So a lock in the app, a refusal by the server and the counts on the plans page can't contradict each other. When a plan ends, nothing is deleted: a paid look falls back to its closest free one and comes back with the plan.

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

**D14 · The widget uses the system font on Android.** Glance can't load custom fonts. Drawing text into a picture would break text size and screen readers. *Since D42 the card is painted with Baloo 2, and takes care of both. Only the age keeps the phone's font.*

**D13 · The app draws the widget's pictures.** Six PNG files per look are rendered once and handed over. The native side needs no copy of the recolouring rules.

**D12 · Characters are finished pictures with grey layers for skin, hair and outfit.** Each layer is multiplied by the chosen colour. Two characters × 6 × 5 × 5 colours look hand-painted at any choice. A new hairstyle needs its own set of six poses.

**D11 · A look is a small map checked against `contracts/character-manifest.json`.** New options need no database change. An app that doesn't know an option falls back to a default.

**D10 · No push provider yet.** No Firebase or Apple account exists. The outbox records `PUSH_NOT_CONFIGURED` instead of pretending. Open apps ask every 20 seconds, widgets about every 30 to 60 minutes. *Revisit when the owner creates the accounts.*

**D9 · Invite codes only, no links.** Links that open the app need a verified domain. *Revisit with the domain.*

**D8 · Failed changes are reported, never queued.** "I'm awake" arriving three hours late would be wrong. The one exception is disconnecting: it takes effect on this phone at once, and is repeated whenever Moly is open until the server knows, even after logging out and in again.

**D7 · The widget has its own read-only token.** If it leaked, someone could read one snapshot. They couldn't write anything or see the account. *Since D34 it can also send a hug or a hi.*

**D6 · Random tokens stored as hashes instead of JWT.** Logging out and disconnecting take effect immediately, and there is no signing key to protect. The cost is one indexed lookup per request.

**D5 · Sign-in by emailed code.** No password to steal or forget, and no paid identity provider. *Revisit for Apple and Google sign-in.*

**D4 · `app.moly.moly` is the application id.** It can change until the first store release and never after.

**D3 · Versions.** Flutter 3.50, Kotlin 2.4, Android Gradle Plugin 9.3, Glance 1.2, WorkManager 2.12, Spring Boot 4.2, Java 25, PostgreSQL 18: all stable releases that are documented to work together.

**D2 · Folder names follow the brief** (`backend/`), routes and default durations follow Plan.md.

**D1 · One source each.** Requirements live in the spec and Plan.md, looks in `theme.json`. Code is generated from `theme.json` and checked, never copied by hand.
