# Couple Companion App --- Product Requirements & Technical Vision

**Document type:** Product vision, MVP specification, and technical
handoff\
**App name:** Moly\
**Version:** 1.0\
**Date:** 29 December 2026\
**Status:** Concept / pre-development

------------------------------------------------------------------------

## 1. Executive summary

We want to build a cross-platform mobile app for couples that gives each
partner a small, customizable virtual character --- a digital
boyfriend/girlfriend companion --- that can appear on the other
partner's phone home screen and, where supported, lock screen.

The product is designed for couples who care about each other but are
busy with work, study, travel, gaming, family, or daily life. They may
not want to send a message every time they wake up, go to sleep, miss
their partner, or become available for a call. Instead, they can make a
tiny status/action update and let their partner notice it through a cute
character and its changing pose or expression.

Example: 1. Partner A taps **"Missing you ❤️"** in the app. 2. The
backend records that event for the couple. 3. Partner B's phone may
receive a silent background update. 4. When the operating system
refreshes the widget, Partner B sees Partner A's character holding a
heart, waving, or thinking about them. 5. Partner B can open the app and
respond with a quick action such as **"Miss you too"**, **"Free for a
call"**, or **"Busy right now"**.

This is not intended to be another chat or social networking app. Its
central promise is:

> **Feel close without having to interrupt each other.**

The experience should feel warm, playful, lightweight, personal, and
private.

------------------------------------------------------------------------

## 2. Product vision and principles

### 2.1 The vision

Create a tiny shared emotional space for two people. Each partner has a
character that represents them. Small actions by one partner change what
the other partner's character displays.

The characters should feel like they are connected, even when the
partners are physically apart.

### 2.2 Product principles

1.  **Low interruption:** No conventional push notification is required
    for every small interaction. The partner can notice changes when
    they naturally look at their phone.
2.  **Mutual consent:** Both people explicitly pair their accounts and
    choose what they share.
3.  **User-controlled status:** Do not infer sensitive activities such
    as sleeping, working, or availability from phone inactivity or
    location.
4.  **Fast actions:** Common interactions should take one or two taps.
5.  **Cross-platform by design:** Android and iOS users must be able to
    pair with each other.
6.  **Delight over complexity:** A small number of polished character
    animations is better than a large collection of unfinished features.
7.  **Honest platform behavior:** Widgets are controlled by their
    operating systems. Never promise instant or continuous updates where
    the OS does not guarantee them.
8.  **Privacy by default:** Only the paired partner can see shared
    status. No public profiles or discoverability are needed for the
    MVP.

------------------------------------------------------------------------

## 3. Target users and use cases

### Primary audience

Couples who: - Are in a relationship but have busy or mismatched
schedules. - Want small signs of affection during the day. - Do not want
to start a full conversation for every little update. - Enjoy cute
characters, customization, games, or digital collectibles. - Use
different phone platforms or brands.

### Example use cases

-   One partner wakes up and wants the other to know.
-   One partner is going to sleep and wants to send a quiet goodnight
    signal.
-   One partner misses the other but does not want to interrupt a
    meeting.
-   One partner is free for a call and wants to communicate that.
-   One partner is working, eating, travelling, gaming, or relaxing.
-   One partner wants to send a hug, kiss, heart, or playful character
    interaction.
-   One partner sees the other's status and responds when convenient.

------------------------------------------------------------------------

## 4. Core product experience

### 4.1 Two connected characters

Each person creates and customizes a character representing themselves.
The partner sees that character in their own widget.

For the MVP: - User A creates Character A. - User B creates Character
B. - User A's phone displays Character B and relevant status from B. -
User B's phone displays Character A and relevant status from A. - The
app may also show both characters together inside the app.

The product can later add a shared virtual room or home where both
characters live together.

### 4.2 Pairing

A couple must be linked intentionally.

Suggested flow: 1. User signs up or logs in. 2. User chooses **Create a
couple**. 3. App generates a one-time pairing code or invitation link.
4. Partner signs up and enters/accepts the invitation. 5. Both users see
a confirmation screen showing who they are pairing with. 6. Both
confirm. 7. The couple space is created and widgets can be configured.

Requirements: - Pairing codes should expire. - A user should belong to
only one active couple in the MVP. - Either partner can disconnect. -
Disconnection should stop future sharing and revoke access to the shared
couple state. - Re-pairing must require a new consent flow.

### 4.3 Quick status actions

The home screen of the app should make common actions obvious and fast.

Suggested MVP actions:

  Action               Meaning                Suggested character state
  -------------------- ---------------------- -----------------------------
  I'm awake ☀️         I have woken up        Character waking/stretching
  Going to sleep 🌙    I am going to sleep    Character in bed/asleep
  Missing you ❤️       I am thinking of you   Character holding a heart
  Free for a call 📞   I can take a call      Character holding a phone
  Busy 💼              I am occupied          Character working
  Working 💻           I am working           Character at a desk
  Eating 🍜            I am eating            Character eating
  Gaming 🎮            I am gaming            Character with a controller
  Travelling 🚗        I am travelling        Character in a vehicle
  Relaxing 🛋️          I am relaxing          Character sitting/resting

The initial release can ship with a smaller set: Awake, Sleeping,
Missing You, Free for a Call, and Busy.

A status should have: - A clear label. - A character pose/animation. - A
creation timestamp. - Optional expiry or duration. - Optional visibility
setting if more privacy controls are introduced.

### 4.4 Responding to a partner

The receiving partner should be able to respond with lightweight
actions: - Miss you too ❤️ - Hug 🤗 - Kiss 😘 - Free now - Call me -
Busy right now - Send a custom short message (later)

Responses should not force the user into a chat screen.

### 4.5 Character reactions

Examples: - "Missing you" makes the character hold a heart or look
thoughtful. - "Free for a call" makes the character hold a phone. -
"Sleeping" makes the character lie in a bed with a moon or sleep
effect. - "Awake" makes the character stretch or wave. - A received hug
makes the character hug a pillow or display a heart. - A received kiss
makes the character blow a kiss.

Animations should be short and lightweight. The static widget state must
still communicate the meaning if animation cannot run.

------------------------------------------------------------------------

## 5. Widget and lock-screen experience

This is a critical part of the product, but it has platform-specific
constraints.

### 5.1 Android

Potential capabilities: - Home-screen app widget showing the partner's
character and current status. - Widget sizes such as small and medium. -
Tap targets for opening the app or triggering a limited supported
action. - Native Android implementation using App Widgets, potentially
Jetpack Glance. - Optional later exploration of lock-screen surfaces
where supported by particular Android versions/devices. Do not make this
a core MVP promise. - Avoid floating overlays over other apps in the
MVP. They require special permissions, can feel intrusive, and vary by
device and Android version.

### 5.2 iOS

Potential capabilities: - Home-screen widgets using WidgetKit. -
Lock-screen widgets using supported WidgetKit families. - Live
Activities using ActivityKit for appropriate, time-bounded experiences
where they add value. - App Intents or supported widget interactions for
actions where the OS permits them.

Important limitations: - Widgets are not continuously running
mini-applications. - iOS controls widget refresh timing and may delay or
coalesce updates. - Live Activities are not a general-purpose
always-running animation surface and have lifecycle and presentation
constraints. - Background execution is limited. - A remote event does
not guarantee an immediate visible widget update.

### 5.3 Animation strategy

Do not design the product around uninterrupted animation on the home
screen or lock screen.

Use a layered strategy: 1. **Static pose:** Every status has a clear
static illustration that works everywhere. 2. **Short animation:** Use
an animated transition or brief effect inside the main app. 3. **Widget
refresh:** When the OS refreshes the widget, display the latest
appropriate pose. 4. **Optional Live Activity:** Evaluate for a
specific, user-initiated experience, not for every status. 5.
**Fallback:** If an update is delayed, show the last known state and its
time, e.g. "Missing you · 10:42 AM".

The character should feel expressive even when only a static image can
be shown.

### 5.4 Cross-platform design rule

The backend must not assume that the receiving device can render a
particular animation. It should communicate a semantic state such as
`MISSING_YOU`, not a platform-specific animation file or widget
instruction.

Each client maps the semantic state to its own available visual asset.

------------------------------------------------------------------------

## 6. "No notifications" product behavior

The intended experience is **quiet presence**, not notification-driven
messaging.

### Desired default

-   No sound.
-   No vibration.
-   No banner notification.
-   No lock-screen notification alert for routine status changes.
-   The partner notices the updated character when they naturally view
    the widget or open the app.

### Technical reality

A server can send a silent/background push to request that an app
refresh data or a widget timeline. However: - Silent pushes are not
guaranteed to arrive immediately. - iOS may throttle or defer background
work. - Android background restrictions and manufacturer battery
management can affect timing. - Widget refresh policies are controlled
by the operating system. - A silent push is still a push delivery
mechanism, even if it does not show an alert.

Therefore, product copy must not promise "instant updates with no
delay." The correct promise is closer to:

> "Your partner's character updates quietly when their phone allows it."

### Recommended update approach

1.  User performs an action.
2.  Client sends an authenticated API request.
3.  Backend validates the action and updates the couple's shared state.
4.  Backend records an event.
5.  Backend may send a silent/background push to the partner's
    registered device.
6.  Receiving app/widget refreshes when permitted.
7.  Widget shows the newest state and timestamp.
8.  App refreshes from the backend whenever opened or resumed.

Use push only as a refresh hint, not as the source of truth. The backend
remains authoritative.

------------------------------------------------------------------------

## 7. Proposed technical architecture

The developer should validate the architecture against current Android
and Apple documentation before implementation.

### 7.1 Recommended high-level stack

  -----------------------------------------------------------------------
  Layer                   Suggested technology    Responsibility
  ----------------------- ----------------------- -----------------------
  Main mobile app         Flutter                 Shared app UI,
                                                  onboarding, pairing,
                                                  actions, settings

  Android widget          Kotlin + Android App    Native Android
                          Widgets / Jetpack       home-screen widget
                          Glance                  

  iOS widget              Swift + WidgetKit       Native iOS home-screen
                                                  and lock-screen widgets

  iOS live surface        Swift + ActivityKit     Optional Live Activity
                                                  use cases

  Backend                 Java + Spring Boot      Authentication,
                                                  couples, status,
                                                  events, permissions,
                                                  APIs

  Database                PostgreSQL or           Persistent users,
                          Firebase/Firestore      couples, events and
                                                  current state

  Push                    FCM and APNs            Silent/background
                                                  update hints where
                                                  supported

  Asset animation         Rive, Lottie, sprite    Character artwork and
                          sheets or native assets in-app animations

  Hosting                 Cloud provider of       API, database, asset
                          choice                  storage and monitoring
  -----------------------------------------------------------------------

A Flutter-first app with native platform extensions is recommended.
Flutter alone does not replace native WidgetKit or Android App Widget
implementations.

### 7.2 Architecture diagram

``` text
                 USER A PHONE
        Flutter app + Android/iOS widget
                       |
                       | HTTPS API
                       v
              JAVA SPRING BOOT API
                       |
          +------------+-------------+
          |            |             |
          v            v             v
       Auth        Couple service   Status/event service
          |            |             |
          +------------+-------------+
                       |
                       v
                  DATABASE
             users / couples /
          memberships / status /
             events / devices
                       |
                       v
               Push dispatch layer
                 /           \
                v             v
             FCM/APNs      FCM/APNs
                |             |
                v             v
          USER B ANDROID   USER B iPHONE
           widget refresh  widget refresh
```

### 7.3 Backend responsibilities

The backend should: - Authenticate users. - Create and manage couple
relationships. - Handle invitation and pairing codes. - Enforce that
only a couple member can read shared couple data. - Accept status
actions. - Store current status and event history. - Apply expiry
rules. - Register and manage device tokens. - Send silent/background
update hints when appropriate. - Handle partner responses. - Support
account deletion and couple disconnection. - Rate-limit actions and
protect against abuse. - Provide an audit trail for important security
events.

### 7.4 Suggested domain model

A possible initial relational model:

**User** - `id` - `display_name` - `email` or authentication provider
ID - `created_at` - `account_status`

**Couple** - `id` - `created_at` - `status` (ACTIVE, DISCONNECTED)

**CoupleMember** - `id` - `couple_id` - `user_id` - `role` (MEMBER_A,
MEMBER_B) - `joined_at` - Unique constraints to prevent duplicate active
membership.

**Character** - `id` - `user_id` - `character_type` - `display_name` -
`appearance_config` (structured customization data) - `updated_at`

**Device** - `id` - `user_id` - `platform` (ANDROID, IOS) -
`push_token` - `app_version` - `last_seen_at` -
`notifications_capability` or delivery preferences

**CurrentStatus** - `id` - `user_id` - `couple_id` - `status_type` -
`message` (optional, length-limited) - `created_at` - `expires_at` -
`visibility`

**StatusEvent** - `id` - `couple_id` - `actor_user_id` -
`recipient_user_id` - `event_type` - `payload` - `created_at` -
`delivery_attempt_status` (operational metadata only)

**Interaction** - `id` - `couple_id` - `sender_user_id` -
`recipient_user_id` - `interaction_type` (HUG, KISS, HEART,
MISS_YOU_TOO, etc.) - `created_at`

Use database migrations and explicit constraints. Avoid storing
unnecessary sensitive information.

### 7.5 Example status API

Potential API design (not final):

``` http
POST /api/v1/status
Authorization: Bearer <access-token>
Content-Type: application/json
```

``` json
{
  "statusType": "MISSING_YOU",
  "message": null,
  "durationMinutes": 240
}
```

Example response:

``` json
{
  "statusId": "status_123",
  "statusType": "MISSING_YOU",
  "createdAt": "2026-12-29T06:30:00Z",
  "expiresAt": "2026-12-29T10:30:00Z"
}
```

Other potential endpoints:

``` text
POST   /api/v1/auth/register
POST   /api/v1/auth/login
POST   /api/v1/couples/invitations
POST   /api/v1/couples/join
GET    /api/v1/couples/me
DELETE /api/v1/couples/me
GET    /api/v1/partner
PUT    /api/v1/character
GET    /api/v1/partner/status
POST   /api/v1/status
DELETE /api/v1/status
POST   /api/v1/interactions
POST   /api/v1/devices/register
DELETE /api/v1/devices/{deviceId}
```

All endpoints are illustrative. The implementation should define request
validation, response formats, authorization, idempotency and error
handling.

### 7.6 Event and state model

Separate **current state** from **events**: - Current state answers:
"What should the partner's character show right now?" - Event history
answers: "What happened, and when?"

Example event:

``` json
{
  "eventType": "STATUS_CHANGED",
  "actorUserId": "user_A",
  "statusType": "FREE_FOR_CALL",
  "createdAt": "2026-12-29T06:30:00Z",
  "expiresAt": "2026-12-29T07:00:00Z"
}
```

The client should render based on semantic values such as: - `AWAKE` -
`SLEEPING` - `MISSING_YOU` - `FREE_FOR_CALL` - `BUSY` - `WORKING` -
`EATING` - `GAMING` - `TRAVELLING` - `RELAXING`

Do not send platform-specific animation implementation details as the
source of truth.

------------------------------------------------------------------------

## 8. Character design and asset system

The character is the product's emotional centre. It needs a consistent
art direction and a scalable asset system.

### 8.1 Initial customization

Keep the first release manageable: - Choose from a small set of original
character bases. - Choose skin tone and hair. - Choose a few outfits. -
Choose a name. - Choose a small number of accessories.

Avoid a complex avatar editor initially.

### 8.2 State-to-asset mapping

Create a documented mapping:

  Semantic state   Static pose           Optional animation
  ---------------- --------------------- -----------------------------------
  AWAKE            Standing/waving       Stretch and wave
  SLEEPING         Lying in bed          Sleep/breathing effect
  MISSING_YOU      Holding a heart       Heart appears / character blushes
  FREE_FOR_CALL    Holding phone         Phone bounce
  BUSY             Focused pose          Typing
  WORKING          At a desk             Typing / coffee
  EATING           Holding food          Small eating loop
  GAMING           Holding controller    Button press
  TRAVELLING       In a vehicle          Gentle movement
  RELAXING         Sitting comfortably   Small idle movement
  RECEIVED_HUG     Hug pose              Short hug reaction
  RECEIVED_KISS    Blowing a kiss        Floating heart

All essential states must have a static fallback image.

### 8.3 Asset delivery

-   Use optimized transparent images or vector assets where practical.
-   Keep widget assets small.
-   Cache assets locally.
-   Avoid requiring the widget to download a large animation every time
    it refreshes.
-   Version asset bundles so older app versions can fall back safely.
-   Ensure character customization does not create unbounded
    combinations of expensive assets.

------------------------------------------------------------------------

## 9. Privacy, safety and consent

This is a relationship product, so privacy and control are core
requirements, not optional extras.

### 9.1 Explicit sharing

-   Both partners must knowingly accept pairing.
-   The app should clearly explain what status information is shared.
-   Users should manually choose statuses.
-   Do not silently infer sleep, work, location, movement, or
    availability.
-   Do not access contacts or location unless a future feature genuinely
    requires it and the user explicitly opts in.

### 9.2 Control and boundaries

-   Users can stop sharing at any time.
-   Users can disconnect from a couple.
-   Users can disable widget display.
-   Users can clear or expire their current status.
-   Users can delete their account and request deletion of associated
    data, subject to applicable legal requirements.
-   Do not show read receipts or "last seen" by default. If considered
    later, make them optional and mutual.

### 9.3 Security

-   Use TLS for network traffic.
-   Store authentication credentials securely.
-   Use short-lived access tokens and a secure refresh-token strategy.
-   Enforce authorization on every couple-scoped API.
-   Never trust a client-supplied `coupleId` without verifying
    membership.
-   Protect invitation codes against guessing and replay.
-   Avoid exposing push tokens or private identifiers to other users.
-   Apply rate limits and abuse prevention.
-   Define a retention policy for event history.
-   Provide account deletion and data export processes appropriate to
    applicable laws.

------------------------------------------------------------------------

## 10. MVP scope

The MVP should prove that two people can pair, create characters, send a
small set of status actions, and see the partner's character update on
their phone.

### Must have

1.  Sign up and login.
2.  Create or join a couple with an invitation code.
3.  Confirm both members.
4.  Create a basic customizable character.
5.  Set and clear status.
6.  MVP statuses: Awake, Sleeping, Missing You, Free for a Call, Busy.
7.  View partner's current status and timestamp inside the app.
8.  Android home-screen widget.
9.  iOS home-screen widget.
10. iOS lock-screen widget if feasible within the first release
    schedule.
11. Backend persistence and authorization.
12. Background update attempts, with honest fallback behavior.
13. Basic interaction responses: Miss you too, Hug, Kiss, Free now,
    Busy.
14. Disconnect and privacy controls.

### Nice to have after core validation

-   Android lock-screen support where available.
-   iOS Live Activity for a carefully scoped use case.
-   More character customization.
-   More poses and animations.
-   Shared virtual room.
-   Couple streaks or anniversaries.
-   Premium outfits and themes.
-   Custom short messages.
-   Multiple pets or additional characters.
-   AI-assisted character generation.

### Explicitly out of scope for MVP

-   Full messaging/chat platform.
-   Voice or video calling built into the app.
-   Location tracking.
-   Automatic sleep detection.
-   Automatic activity detection.
-   Social feed or public profiles.
-   Floating overlay pet on Android.
-   Always-running animations on widgets.
-   AI companion conversations.

------------------------------------------------------------------------

## 11. User journeys

### Journey A: First-time setup

1.  User installs app.
2.  User creates an account.
3.  User selects a character.
4.  User customizes name and basic appearance.
5.  User creates a couple invitation.
6.  Partner accepts invitation and confirms pairing.
7.  Both users see the connected couple space.
8.  App explains widget setup and limitations.
9.  Each user adds the widget to their home screen.

### Journey B: Send "Missing you"

1.  User opens app.
2.  User taps "Missing you".
3.  App confirms the action visually.
4.  Backend updates current status and creates an event.
5.  Backend attempts a silent/background refresh hint to the partner's
    device.
6.  Partner's widget shows the latest available state when refreshed.
7.  Partner can open app and tap "Miss you too".

### Journey C: Going to sleep

1.  User taps "Going to sleep".
2.  Character changes to sleeping pose.
3.  Status is shared with partner.
4.  Status expires after the selected duration or is replaced by a later
    status.
5.  On waking, user taps "I'm awake".

### Journey D: Free for a call

1.  User taps "Free for a call".
2.  Partner's character view shows a phone pose and "Free for a call".
3.  Partner can tap "Call me" or "Busy right now".
4.  The app does not initiate a phone call automatically.

------------------------------------------------------------------------

## 12. UX and visual direction

Desired visual feel: - Cute, warm, modern, and emotionally expressive. -
Original characters, not copies of an existing game, app mascot, or
copyrighted character. - Soft colours, rounded shapes, friendly
typography. - A calm interface that does not feel like a productivity
dashboard. - Character art should remain legible at small widget sizes.

Potential visual directions: - Pixel-art characters. - Soft 2D
illustrated characters. - Kawaii-inspired original mascots. - Small
3D-style characters rendered as static images.

The first prototype should test two art directions with real widget-size
mockups before committing.

### Suggested main app screens

1.  Welcome / onboarding.
2.  Sign up / login.
3.  Create or join couple.
4.  Character creator.
5.  Couple home screen.
6.  Quick actions panel.
7.  Partner status and response screen.
8.  Widget setup guide.
9.  Character customization.
10. Privacy and settings.

### Couple home screen concept

The main screen should show: - Both characters. - Each person's current
status. - Last status update time. - Quick actions. - A small shared
environment or background. - A clear indication when a status has
expired or is stale.

------------------------------------------------------------------------

## 13. Reliability and edge cases

The implementation must consider:

-   Partner is offline.
-   Phone is in battery saver mode.
-   Push permission is disabled.
-   Silent push is delayed or not delivered.
-   Widget has not refreshed.
-   User changes status several times quickly.
-   Status expires while the partner is offline.
-   User reinstalls app and receives a new device token.
-   User has multiple devices.
-   One partner disconnects.
-   Pairing invitation expires.
-   A request is retried after a network timeout.
-   An older app version receives a new status type.
-   The same event is delivered more than once.

Recommended behavior: - Backend state is authoritative. - Events and API
actions should be idempotent where appropriate. - Every status includes
a timestamp and expiry. - Widgets should show a stale timestamp when
relevant rather than pretending the state is current. - Clients should
fetch the latest state when the app opens. - Unknown status types should
degrade gracefully to a default character pose and text. - Never assume
push delivery means the widget was actually refreshed or seen.

------------------------------------------------------------------------

## 14. Analytics and success metrics

Measure product usefulness without collecting unnecessary personal data.

Possible metrics: - Account creation completion rate. - Couple pairing
completion rate. - Percentage of paired users who add a widget. - First
status action completion. - Weekly active couples. - Status actions per
active couple per week. - Partner response rate. - Widget refresh
success where measurable. - Day 1, Day 7 and Day 30 retention. -
Disconnect rate. - Crash-free sessions.

A useful activation definition:

> A couple is activated when both partners have joined, both have
> created a character, and at least one partner has successfully sent a
> status that the other partner can see in the app.

Do not treat a push request as proof that the other person saw the
update.

------------------------------------------------------------------------

## 15. Development roadmap

### Phase 0 --- Feasibility prototype

Goal: Prove the riskiest technical assumptions before building the full
product.

Build: - A minimal Flutter app. - A basic Spring Boot API. - Two test
accounts paired together. - A status update flow. - One Android
widget. - One iOS widget. - A simple static character with three states.

Validate: - Android widget can display partner state. - iOS widget can
display partner state. - Cross-platform pairing works. - Remote refresh
behavior is acceptable. - The UI remains useful when refresh is delayed.

### Phase 1 --- MVP foundation

Build: - Authentication. - Pairing and consent. - Character creation. -
Core status actions. - Current status and event persistence. - Partner
response actions. - Privacy and disconnect. - Basic telemetry and crash
reporting.

### Phase 2 --- Native widget polish

Build: - Widget sizes and layouts. - iOS lock-screen widget. - Android
widget configuration. - Static pose library. - Refresh strategy and
stale-state UI. - Widget onboarding instructions.

### Phase 3 --- Delight and retention

Build: - More character poses. - In-app short animations. - Additional
quick actions. - Shared environment. - Customization and accessories. -
Anniversary and special-day interactions.

### Phase 4 --- Monetization and scale

Explore: - Premium themes and outfits. - Premium character packs. -
Exclusive interactions. - Subscription or one-time purchases. -
Additional localization. - Infrastructure scaling and operational
improvements.

------------------------------------------------------------------------

## 16. Key technical questions to investigate before committing

The engineering team or AI coding assistant must verify these against
current official platform documentation:

1.  What widget refresh limits and scheduling behavior apply to the
    current supported iOS versions?
2.  What is the current behavior and limitation of silent/background
    APNs pushes?
3.  Which WidgetKit widget families are suitable for home and lock
    screens?
4.  Is ActivityKit appropriate for any specific user-initiated
    interaction, and what are its lifecycle constraints?
5.  What Android versions and launchers support the intended widget
    behavior?
6.  Should Android use Jetpack Glance or classic App Widgets for the
    required interactions?
7.  What are the current background execution and notification
    restrictions on major Android manufacturers?
8.  How should Flutter communicate with native widget extensions and
    share cached state?
9.  How will iOS widget extensions access the latest shared data
    securely, for example through an App Group container and controlled
    refresh?
10. What is the most reliable cross-platform strategy for device-token
    registration and silent update hints?

Do not assume a third-party Flutter widget package can provide every
native capability. Confirm the native extension requirements.

------------------------------------------------------------------------

## 17. Risks and mitigations

  -----------------------------------------------------------------------
  Risk                    Why it matters          Mitigation
  ----------------------- ----------------------- -----------------------
  Delayed widget updates  The core experience     Prototype early; show
                          depends on partner      timestamps; refresh on
                          seeing a state change   app open

  iOS background          Silent updates are not  Treat push as a hint,
  restrictions            guaranteed              not a guarantee

  Widget animation limits Continuous animation    Use expressive static
                          may not be possible     poses and in-app
                                                  animation

  Cross-platform          Flutter does not        Build native widget
  complexity              eliminate native widget prototypes in Phase 0
                          work                    

  Privacy concerns        Relationship status can Explicit pairing,
                          be sensitive            manual sharing,
                                                  disconnect controls

  Too many features       Could delay the core    Keep MVP narrowly
                          experience              focused

  Poor character art      Character is the        Test small-size designs
                          emotional hook          before production

  Battery/data use        Excessive refreshes     Coalesce updates and
                          harm experience         use OS scheduling
  -----------------------------------------------------------------------

------------------------------------------------------------------------

## 18. Product acceptance criteria for the first prototype

The prototype is successful when:

1.  Two test users can create accounts.
2.  They can pair using an invitation code.
3.  Each can create a basic character.
4.  User A can set `MISSING_YOU`.
5.  User B can retrieve User A's current status from the backend.
6.  User B's widget can display the corresponding character pose after a
    permitted refresh.
7.  The same flow works in reverse.
8.  Android-to-iOS and iOS-to-Android pairing both work.
9.  The app does not show a visible alert for routine status changes by
    default.
10. If an update is delayed, the interface does not falsely claim it is
    current.
11. Either user can disconnect and stop future sharing.
12. One user's data cannot be accessed by an unrelated account.

------------------------------------------------------------------------

## 19. What we want the AI development assistant to do

Use this document as the product source of truth. Do not immediately
generate the entire production app in one step.

Work in the following order:

### Step 1 --- Review and challenge the concept

-   Identify technical assumptions that are incorrect or risky.
-   Research current official Android and Apple documentation for
    widgets, lock-screen widgets, Live Activities, silent pushes, and
    background execution.
-   Separate guaranteed capabilities from best-effort behavior.
-   Recommend the smallest feasible cross-platform prototype.

### Step 2 --- Produce implementation architecture

-   Propose Flutter project structure.
-   Propose Spring Boot service structure.
-   Define database schema and migrations.
-   Define API contracts.
-   Define authentication and authorization.
-   Define event/state semantics.
-   Define native Android and iOS widget integration.

### Step 3 --- Build a technical proof of concept

-   Two users.
-   One couple.
-   Three statuses: AWAKE, SLEEPING, MISSING_YOU.
-   One basic character with static poses.
-   Android home-screen widget.
-   iOS home-screen widget.
-   Cross-platform backend synchronization.

### Step 4 --- Test platform limitations

-   Test foreground and background behavior.
-   Test with app terminated where platform permits.
-   Test battery saver / low power conditions.
-   Test disabled push permissions.
-   Record actual refresh latency and failure cases.
-   Do not claim real-time behavior unless measured and supported.

### Step 5 --- Expand into MVP

Only after the proof of concept succeeds, implement the full MVP
described above.

### Engineering expectations

-   Use clean, maintainable code.
-   Keep platform-specific functionality behind clear interfaces.
-   Include tests for authorization and couple isolation.
-   Include API documentation.
-   Include setup instructions.
-   Use environment variables/secrets management.
-   Add structured logging without logging sensitive status content
    unnecessarily.
-   Document platform-specific manual setup.
-   Do not hardcode credentials or production identifiers.
-   Do not invent unsupported OS behavior.
-   Ask before making major product-scope changes.

------------------------------------------------------------------------

## 20. Final product statement

We are building a cross-platform couples app where each partner has a
customizable virtual character that appears on the other partner's phone
through home-screen and supported lock-screen widgets.

Partners can share small, intentional signals --- awake, sleeping,
missing you, free for a call, busy, and other everyday activities ---
without having to start a conversation or interrupt each other with
conventional notifications.

The app should make two people feel quietly connected throughout the
day.

**It is not about sending more messages. It is about making small
moments of affection visible.**
