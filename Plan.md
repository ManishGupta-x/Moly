# Moly • Product design and delivery plan

## Final visual selection

Use [Soft Delivery, design 12](Moly-Final.html) with **Baloo 2, font 05**, throughout the app. This selection supersedes the earlier visual recommendations below. The selected reply screen uses the Soft Paws palette, a cream postcard tilted −3°, the partner signature, a status with its sharing time, one prominent reply and three compact alternatives. The approved reference shows the card blank. Artwork inside it remains undecided.

### Global theme and reusable components

[theme.json](theme.json) is the single source for shared visual values. Edit the named roles there. The final HTML preview reads the font family, palette, button radius, action gap and postcard styling when rebuilt with `node build-final.cjs`. It preserves the screenshot’s compact type sizes and fixed frame. The gallery remains a separate design exploration.

Implement the following in week one, before building individual screens.

1. Generate typed Dart, Swift and Kotlin values from the same JSON at build time. Validate required roles, font availability and foreground/background contrast. Fail CI when generated files are stale. Keep preview-only values out of mobile builds.
2. Set Flutter’s root MaterialApp theme using ThemeData, ColorScheme and TextTheme. Put spacing, corners, postcard appearance and motion in a ThemeExtension. Screens use semantic roles such as primary and onPrimary. Avoid hardcoded brand colors, font families or one-off text styles.
3. Build shared primary and secondary buttons, status captions, postcard, input fields and sheets. Define pressed, disabled, focused and error states centrally. Reuse the components across onboarding, pairing, home, replies and settings.
4. Bundle Baloo 2 in the required weights with its license. Respect system text scaling, script-specific fallbacks, right-to-left layout and reduced motion. Use the platform font when a glyph or widget surface requires it. Keep translated strings separate from visual tokens.
5. Map the generated roles to SwiftUI and Glance. Check tinted and monochrome widgets independently. Additional color schemes should override the same roles while preserving the approved light theme as the default.

**Acceptance test** — change the primary color and font family once, regenerate and verify onboarding, home, replies, settings and both widgets. Check long translations, 200% text scaling, contrast and 48-unit app touch targets. Restore the approved defaults and capture reference screenshots.

The selected name is **Moly**. Trademark and store availability remain unchecked. Earlier illustration boards retain the original working title. Based on [Couple Companion v1](couple_companion_product_spec.md). Open [the local demo](Moly.html) in a browser. The boards show the intended experience. The demo simulates three states and a reply on one computer. Native feasibility and customer demand remain untested.

## 1. What would make someone invite their partner?

Start with couples whose breaks rarely overlap. One is heading to bed while the other still has three hours of work. A text may feel like a request to talk. A drawing of a familiar person curled under a blanket can say goodnight with no expectation of a reply.

**Store promise** — “Put your favorite person on your home screen.” Follow immediately with “They choose what to share. Updates appear when your phone refreshes.” Show the other phone in the first screenshot. Opening with the character editor alone could make this look like a single-player dress-up app.

**Signature detail** — Each partner gets half a strawberry. When the second person confirms, the two halves meet on the window ledge. Keep the whole fruit there permanently, including on days neither person sends anything. The animation runs once in the app, with a still version for reduced motion. The two recognizable details that travel across surfaces are the partner’s chosen accessory and the prop that explains their moment.

| Moment | What one person does | What the other gets | Why try it again |
|---|---|---|---|
| Morning commute | Taps Awake | A wave on the next refresh | A familiar hello on mismatched schedules |
| Midday meeting | Sends a hug while Busy | A small in-app hug when they return | Affection without suggesting availability |
| Short break | Shares Free for a call | A dated window with an end time | Helps find an overlap without a calendar |
| Bedtime | Chooses Sleeping | A tucked-in character | A closing ritual, even across time zones |

Do not make silence change the character’s mood. No wilted plant, broken streak, missed-day count, activity log, partner reminders, read receipts or relationship score. Never assume gender, relationship roles, exclusive device ownership or a shared time zone. Both people have identical permissions.

## 2. Design the first five minutes

![Pairing concept](pairing.png)

1. **Show the payoff before sign-in.** Let the visitor tap a sample heart and see the partner widget preview change. Label it “Preview”. Use the two welcome buttons to remember create or join intent through sign-in. Offer email code sign-in for the pilot.
2. **Make a recognizable self.** Ask for a nickname, offer a ready-made look, then one memorable detail such as a flower clip. Allow all styles for everyone. Show “This is how you’ll look on their phone.” Save edits for later. Never require a selfie.
3. **Give the inviter something worth sending.** Preview their own character holding half a strawberry. Suggested share text — “I made a tiny me for your home screen. Want to pair up? We can send quiet little hellos.” Open the system share sheet only on tap. Let them copy a code instead. Avoid names and secrets in link previews. A personalized image attachment is optional and requires preview and explicit selection.
4. **Make joining easy.** A verified link opens the join screen. If the app is missing, offer store links and a copyable code on a minimal landing page. Preserve pending intent through sign-in or let them enter the code again. While waiting, the creator can try sample poses, cancel or replace the invite. Never show whether someone opened it.
5. **Get two decisions.** After a deliberate claim show only nicknames and portraits. Both see “You’ll share your character, moments, replies and the times you send them. Anyone looking at a phone may see its widget.” Offer Confirm and Decline equally on both phones. No state sharing until both confirm. On expiry or decline, show “This invite is closed” with a fresh start.
6. **Let them give first.** Reveal the shared window seat. Offer “Send a first hello” with an Awake preview and Skip. If Awake would be misleading, choose another moment or skip. Show “Shared” only after the server accepts. The other person can respond later.
7. **Offer the widget after a real moment.** Show the partner’s actual pose, size options, a privacy preview and Maybe later. iPhone instructions should walk through editing the Home Screen and adding Moly from the widget gallery. Android instructions should cover long-pressing the home screen, opening Widgets and placing Moly. Verify labels on supported devices and offer troubleshooting in Settings. No recurring nag.

## 3. Everyday navigation and behavior

![Home, reply and widget setup](home.png)

Use one main screen. Place the partner on the left and self on the right, identified in text. Tapping the partner opens quick replies. Tapping your own caption opens duration, clear and edit character. The gear opens Widget, Sharing, Account and Help. A widget tap opens the authenticated partner view, checks fresh state and offers replies. Never send from an accidental tap.

| Choice | Pose | Proposed default | When the recipient opens it |
|---|---|---|---|
| Awake | Sun and wave | 2 h | Hug first |
| Sleeping | Quilt and moon | 8 h | Kiss first, no wake-up alert |
| Missing you | Heart pillow | 4 h | Miss you too first |
| Free for a call | Phone at ear | 30 min | Free now or Busy right now |
| Busy | Laptop | 2 h | Hug first, no question about returning |

These durations are pilot assumptions. Show the default before sharing, allow an edit from the self caption and keep Clear visible. One current status per sender. A new one replaces the old one. Explain that Missing you replaces Busy. Use a Hug to send affection while keeping Busy. Test whether couples want a separate persistent availability field before adding one.

**Reply policy.** Miss you too, Hug, Kiss, Free now and Busy right now are independent interactions. Keep only the latest active incoming response in the app, with its sender and time. Give Free now 15 minutes and Busy right now 30 minutes, other replies 4 hours. State these limits in the sheet. No automated calling. Do not replay old reactions on every launch. The recipient’s widget continues to represent the sender’s current status.

| Condition | Required UI and behavior |
|---|---|
| No moment or expired | Neutral character, “No moment shared”. No inference from inactivity. |
| Offline read | “Last updated Tue 10:42 AM” with date in viewer time. Never show a live dot. |
| Short window | “Free until Tue 3:30 PM” even on the smallest widget. Recheck when opened. If expired, remove Free now as a contextual reply. |
| Offline write | “Couldn’t share. Try again.” No automatic late delivery of availability. Resolve ambiguous timeouts by fetching state and retrying the same request ID only while valid. |
| Pause sharing | Clear outgoing moment and active replies, block new sends, show neutral partner view. Resume starts empty. |
| Hide on this device | Replace all local widgets with generic art and remove the partner snapshot. Keep this separate from stopping outgoing sharing. |
| Disconnect | Explain cached copies, confirm once, revoke without partner approval. Clear this device immediately. A remote offline screen can retain old pixels until refresh. Show pending revocation if offline and retry. |
| Delete account | Reauthenticate, disconnect, revoke sessions, queue erasure and show completion status. Provide personal export excluding the other person’s data. |

## 4. Art direction and production

![Widget art comparison](widgets.png)

Lead with gouache for the tender gestures. Keep pixel art as a challenger until tested. Use the demo at 100% zoom for a 160 CSS pixel comparison, then repeat with native sizes, tinted rendering, enlarged text and different launchers. A browser square is only an approximation.

- Design around a 390-unit phone with 20-unit gutters, 8-unit spacing rhythm, 24-unit corners, 48-unit minimum tap areas. At small widths switch the five actions to wrapping rows of three and two. Keep controls scrollable at large text sizes.
- Apply the global Soft Paws palette and Baloo 2 type styles. Verify contrast, focus order, VoiceOver and TalkBack. Pair each pose with text. Read “Mira shared Missing you at 10:42 AM” as one unit.
- Production handoff requires separate transparent layers for hair back, body, clothes, face, hair front, hand-held prop, hands and accessory. Anchor hands, hairline and eyes per pose. Composite each person independently onto a common background. Keep identical space on both sides. The generated boards are references, not sliced production sprites.
- Start with one base, neutral plus three poses, two looks. For beta add the other two poses, six skin tones, four hairstyles, three outfits and one optional clip. This gives 144 looks and 864 pose combinations from modular layers. Generate a contact sheet in CI to catch clipping. Keep a bundled neutral fallback and cache only the selected looks. Render text natively for localization.
- Pick one logo across screens. Use the split berry with the rounded Home wordmark. For Busy, add the laptop to Kai’s side in the final art. The concept board currently communicates it through the caption. Keep texture out of text areas.
- Run a blind test with 8–12 couples, independently randomizing art order per person. Show each pose for two seconds without its label, then with it. Ask “What did they choose?” and “Would you keep this on your phone?” Compare correct readings, preference and reasons for hiding it. If either style falls below 80% correct recognition, simplify props before buying more art. Treat this as directional research.

## 5. How to attract and keep couples

| Stage | Experiment | What to learn |
|---|---|---|
| Discovery | Compare a 12-second two-phone demo against a “make a tiny you” creator clip. Show tap, time passing, widget and optional hug. Use fictional names. | Which brings more activated pairs per 100 attributed installs? |
| Invitation | Compare the sample invite above with a neutral link. Ask invitees separately what they thought they were agreeing to. | Do both people understand control and privacy? |
| First return | Offer widget setup after first send versus first received moment. Always allow Skip. | Which leads to more pairs still using the app after seven days? |
| Week two | Interview each partner privately about a moment that felt sweet, missed or demanding. Include people who unpaired. | Do people feel closer or monitored? |
| After validation | Test matched outfits or a shared seasonal background chosen together. | Would they pay once for a theme both can enjoy? |

Start with 10 observed pairs, then a 30–50 pair private pilot across mixed schedules and phone combinations. Recruit through opt-in long-distance, study and shift-work communities with moderator permission. Small pilots uncover problems. Use larger cohorts sized from observed conversion before declaring an experiment winner.

**Measure the pair.** Define activation within 48 hours of pairing as two confirmed accounts, two saved characters, one accepted status and a successful partner app fetch containing it. This measures availability to the client. It cannot prove attention. Track invite-to-pair conversion within 24 hours by unique inviter, including reissues only once. Track each partner’s first contribution separately.

**Primary retention signal** — fraction of activated pairs where each partner sends at least one moment or reply during days 7–13. Repeat during days 28–34. Keep disconnected pairs in the denominator. Pair it with private feedback because a happy passive widget user can look inactive. Collect widget setup self-reports separately from observable installations. Never count push acceptance as a view.

**Proposed pilot decisions** — If fewer than half of inviters pair, observe joining before spending on acquisition. If fewer than 60% of new pairs activate, simplify first exchange. If fewer than 30% of activated pairs contribute mutually in week two, interview both sides before adding collectibles. These are starting thresholds, not industry benchmarks. Investigate reports of pressure or exposure immediately. Keep pairing, core poses, widgets, privacy and disconnect free. Defer paid features until recurring use is clear.

## 6. Engineering handoff

[Browse the original design explorations](Moly-50.html). Use #12 with font #05 as the baseline. Apply the global theme to availability and widget setup too.

### Platform decisions

| Surface | Implementation and limit |
|---|---|
| iPhone Home Screen | Start with systemSmall and systemMedium. Publish a current entry and a neutral expiry entry. Reload requests are budgeted. Never calculate a promised delivery time from an average. [WidgetKit timelines](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date) |
| iPhone refresh | Test app background APNs with content-available, background type and priority 5. Coalesce changes. Apple advises a few per hour at most and may discard them. Separately test supported WidgetKit push tokens with a provider capable of fetching fresh authorized state. A cache-only reload cannot fetch new state. [Background updates](https://developer.apple.com/documentation/usernotifications/pushing-background-updates-to-your-app) and [WidgetKit push](https://developer.apple.com/documentation/WidgetKit/Updating-widgets-with-widgetkit-push-notifications) |
| Lock screen | Trial an opt-in accessoryRectangular with a monochrome symbol and time after home widgets pass. Default to generic art on exposed surfaces. Defer Live Activities. Their active lifetime is bounded and persistent relationship presence has no clear end. [Accessory family](https://developer.apple.com/documentation/widgetkit/widgetfamily/accessoryrectangular) and [ActivityKit](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities) |
| Android | Start with Kotlin Glance, read local data and call updateAll after successful sync. Compare RemoteViews only if sizing or rendering fails. Periodic widget configuration has a 30-minute minimum. This does not impose that delay on every event-driven request. Normal-priority FCM data can wait in Doze. Use unique WorkManager work for deferred refresh. [Glance](https://developer.android.com/develop/ui/compose/glance/glance-app-widget), [periodic updates](https://developer.android.com/develop/ui/views/appwidgets/advanced) and [FCM](https://firebase.google.com/docs/cloud-messaging/android/message-priority) |
| Flutter | Use a typed platform channel for writing a versioned snapshot, requesting reloads and erasing data. Keep native background paths independent of an open Flutter UI. [Flutter channels](https://docs.flutter.dev/platform-integration/platform-channels) |

**Unverified until the device trial** — minimum OS coverage, launcher resizing and tinting, manufacturer power management, silent refresh latency and lock-screen privacy. Test actual target devices before listing support. No Android lock-screen commitment.

### Suggested repository

~~~text
mobile/
  lib/core/                 session, HTTP client, clock, error mapping
  lib/features/             auth, pairing, avatar, home, reactions, widget_guide, privacy
  lib/platform/             WidgetBridge, push registration, deep links
  ios/Runner/               APNs handler, shared snapshot writer
  ios/MolyWidget/           Swift timeline provider, small and medium views
  android/app/              Kotlin Glance receiver, FCM handler, sync worker
  integration_test/         two-account journeys, accessibility
server/
  src/main/java/app/moly/   identity, pairing, character, presence, interaction,
                            device, outbox, privacy (one Spring Boot service)
  src/main/resources/db/migration/
  src/test/                 PostgreSQL integration and concurrency tests
contracts/                  OpenAPI, snapshot schema, fixtures
art/                        source layers, manifest, preview sheets
ops/                        environments, dashboards, restore and deletion runbooks
~~~

Use PostgreSQL for transactional pairing. Keep one deployable API and one worker using the same codebase. A successful write commits the current projection, a short-lived event and an outbox entry together. The worker rechecks membership, coalesces queued revisions per device, skips obsolete jobs, retries transient failures with backoff and drops invalid tokens. No push payload contains a nickname or moment. Rotate device registrations on token change, reinstall and login. Unregister on logout.

### Migration sequence

Use UUID primary keys, UTC timestamptz and explicit foreign keys. Every migration gets an empty-database and prior-version upgrade test.

| Migration | Tables and invariants |
|---|---|
| V1 | users(id, provider_subject unique, nickname, state, created_at), characters(user_id PK, look_json, asset_version, revision). Validate customization against the manifest. |
| V2 | invites(id, owner_id, code_digest unique, claimant_id, expires_at, closed_at), confirmations(invite_id, user_id, confirmed_at) unique per person. Reject self-claim and bind one claimant atomically. |
| V3 | couples(id, state, revision, created_at, ended_at), members(couple_id, user_id, slot, paused, left_at). Composite primary key, unique couple/slot, slot A or B, partial unique user_id where left_at is null. Lock both user rows in consistent order for second confirmation. Insert both members in one transaction. |
| V4 | current_status(couple_id, user_id, kind, created_at, expires_at, version) keyed by membership. events(id, couple_id, actor_id, kind, revision, created_at, expires_at), interactions(id, couple_id, actor_id, kind, created_at, expires_at). Enforce actor membership and positive durations. |
| V5 | devices(id, user_id, platform, encrypted_token, updated_at), outbox(id, couple_id, revision, attempt, next_attempt_at), requests(user_id, request_id, request_digest, result_revision). Unique request per user. Index due work and expiries. |
| V6 | deletion_jobs, security_audit and expiry cleanup. Pilot proposal — remove expired content promptly, purge event content within 24 hours, keep content-free operational counts for 30 days. Test backup expiry and deletion replay after restore. Confirm retention before public launch. |

### API contract for the first sprint

Use /v1 over HTTPS. A managed identity provider handles email code verification. Validate issuer, audience, signature and expiry server-side. Store refresh credentials only in platform secure storage. Derive the actor from authentication and the recipient from the active membership. Require the expected pairing ID on every paired mutation and check it against current membership to prevent replay into a later pairing. Include Idempotency-Key on writes. Reject reuse with different bodies. Recheck access before returning any cached result.

| Route | Input → outcome |
|---|---|
| PUT /me/character | nickname and allowlisted look → character revision |
| POST /invites | empty → inviteId, one-time code, expiry in 15 minutes. Rate-limit creation and guesses. Redact secrets from URLs and logs. |
| POST /invites/claim | code → pending invite and minimal profiles. Consume code once. |
| POST /invites/{id}/confirm | explicit consent → pending or active. GET /invites/{id} resumes. DELETE cancels a pending invitation. |
| GET /pair | both visible poses, timestamps, active reaction, serverTime, revision and pairId. No activity history. |
| PUT /pair/status | kind, durationMinutes, expected status version → authoritative timestamps and new revision. DELETE clears. |
| POST /pair/interactions | kind and optional source status ID → expiring reaction. Reject an expired contextual call reply. |
| PUT /devices/{installationId} | platform, transport, token → registered for current user. DELETE removes. |
| PUT /pair/sharing | paused flag → new revision. DELETE /pair ends sharing for both, invalidates pending work and prevents further reads. |
| POST /me/export, DELETE /me | reauthenticated request → private job reference. GET /me/jobs/{id} returns owner-only status while account is accessible. |

~~~json
{ "kind": "MISSING_YOU", "durationMinutes": 240, "expectedVersion": 2 }
~~~
~~~json
{ "kind": "MISSING_YOU", "version": 3, "revision": 19,
  "createdAt": "2026-12-29T06:30:00Z", "expiresAt": "2026-12-29T10:30:00Z" }
~~~

Use 401 for expired sessions, 403 for prohibited operations, 404 for inaccessible resources, 409 for conflicting state, 410 for closed invites, 422 for invalid input and 429 with retry guidance for throttling. Never expose another couple’s existence through error details.

**Snapshot rules.** Fetch on resume, widget open and permitted background work. Serialize writes per account. Match session generation and pairing ID before comparing revisions. Ignore late responses from older sessions, discard older revisions, check expiry even on equal revisions. Persist only a versioned display snapshot in an iOS App Group or private Android storage. Never put bearer tokens in display data. Render neutral art for unknown enums. On confirmed access loss purge cached art and state, reload all widget instances and block old in-flight writes. A transient network failure shows the dated fallback.

## 7. Estimated delivery and exit criteria

Assume one Flutter engineer, one backend engineer, a native engineer comfortable on both platforms and part-time design, illustration and QA. Estimate 10–12 weeks to a private beta with a further two weeks for feedback. Re-estimate after week two. Plan for a Mac with Xcode, signing access, iPhones and multiple Android devices alongside the Windows workspace.

| Week | Responsible team and output | Pass condition |
|---|---|---|
| 1 | Design tests both styles. Backend sets up local PostgreSQL, migrations, test identity and membership. Mobile creates two accounts and a basic look. | Fresh checkout starts with documented test accounts and no committed secrets. Both people explicitly confirm. |
| 2 | Native and Flutter build one widget per OS, three poses and foreground sync. Backend adds outbox and hints. | A sends Missing you, B fetches and displays it on permitted refresh. Reverse platforms and repeat. A third account is denied. Disconnect stops new reads. No routine alert. |
| 3–4 | Harden auth, invitation recovery, concurrent claims, session switching, deletion and pause. | Concurrent pairing cannot create two active couples. Reinstall, expired invite and stale token tests pass. |
| 5–6 | Add five statuses, five replies, clear, duration changes, accessory layers and accessibility. | Hug preserves Busy. Delayed availability never appears open-ended. Both directions work with large text and screen readers. |
| 7–8 | Deliver two sizes, widget guides, token rotation, power-saving tests and redaction. | Timings and misses documented per device. Only trial lock screen if privacy tests pass. |
| 9–10 | Run internal builds, schema rollback rehearsal, privacy review and observed sessions. | No known cross-couple exposure, duplicate reactions or unwanted alerts. Recheck all twelve prototype criteria in the spec. |
| 11–12 | Reserve for platform fixes and staged beta rollout. | Feature flags can disable background hints without breaking foreground use. Support and incident owners assigned. |

### Device experiment and release decision

Run iPhone → Android, Android → iPhone and same-platform controls. Cover current and oldest proposed OS, Pixel, Samsung and a manufacturer common to the pilot. Record launcher and build. Repeat in foreground, background, terminated, force-stopped, power saver, disabled permissions, offline recovery, rapid replacements, clock changes and two devices per account. Include disconnect during an outstanding fetch.

Record one row per run with anonymous run ID, OS, power state, sender commit, hint acceptance, recipient fetch, cache write, reload request, observed widget change, visible expiry and unexpected alerts. Use screen recordings with test accounts for actual visible changes. Report median and p95 for observed updates plus the fraction still absent at 1, 5 and 30 minutes. Keep misses in the denominator. Never equate a reload request with a visible result.

**Stop at the prototype gate** if an unrelated user can read a moment, routine signals create visible alerts, or the basic loop fails in either direction. If many 30-minute windows arrive too late, retain the explicit end time and test foreground-only availability with users before expanding that feature. Keep chat, tracking, AI conversation, live overlays and a full room economy outside this release.


