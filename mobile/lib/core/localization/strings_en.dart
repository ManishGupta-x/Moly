// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Little moments of love.';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String get settings => 'Settings';

  @override
  String get welcomeTitle => 'A little closer.';

  @override
  String get welcomeBody => 'Leave a quiet sign on each other’s home screen.';

  @override
  String get welcomeStart => 'Create your character';

  @override
  String get welcomeSignIn => 'I already have an account';

  @override
  String get welcomePromise => 'You choose what to share. Updates appear when your phones refresh.';

  @override
  String get signUpTitle => 'Let’s get started';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHelp => 'We’ll send you a 6-digit code. No password needed.';

  @override
  String get emailInvalid => 'That doesn’t look like an email address.';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeTitle => 'Check your email';

  @override
  String codeSentTo(String email) {
    return 'We sent a code to $email.';
  }

  @override
  String get codeLabel => '6-digit code';

  @override
  String get codeSubmit => 'Continue';

  @override
  String get codeAgain => 'Send a new code';

  @override
  String get codeResent => 'A new code is on its way.';

  @override
  String get characterTitle => 'Your little self';

  @override
  String get characterHint => 'This is how you’ll look on their phone.';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get nicknameMissing => 'What does your partner call you?';

  @override
  String get optionBase => 'Character';

  @override
  String get optionSkin => 'Skin';

  @override
  String get optionHairColor => 'Hair';

  @override
  String get optionOutfitColor => 'Outfit';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number of $count';
  }

  @override
  String get characterSave => 'That’s me';

  @override
  String get pairTitle => 'Find each other';

  @override
  String get pairBody => 'Moly is only for the two of you. Pairing needs a yes from both.';

  @override
  String get pairCreate => 'Create an invite';

  @override
  String get pairHaveCode => 'I have a code';

  @override
  String get pairCodeLabel => 'Invite code';

  @override
  String get pairCodeJoin => 'Join';

  @override
  String get disconnectPending =>
      'Your last pairing is ended on this phone. Keep Moly open until you’re online, so it ends for both of you.';

  @override
  String get explore => 'Explore Moly first';

  @override
  String exploreNote(String name) {
    return 'You’re just looking around. $name is a sample partner, so nothing is sent.';
  }

  @override
  String get exploreNext => 'Next moment';

  @override
  String get exploreKeep => 'Keep exploring';

  @override
  String get needsPartnerTitle => 'You need a partner first';

  @override
  String get needsPartnerBody =>
      'This was only a preview. Invite your person, and your moments, hugs and kisses go to each other’s phones.';

  @override
  String get inviteTitle => 'Invite your person';

  @override
  String get inviteBody => 'Share this code. It works once, for 15 minutes.';

  @override
  String inviteCodeSpoken(String code) {
    return 'Invite code $code';
  }

  @override
  String get inviteShare => 'Share the code';

  @override
  String inviteShareText(String code) {
    return 'I made a tiny me for your home screen. Want to pair up on Moly? My code is $code';
  }

  @override
  String get inviteWaiting => 'Waiting for your person to enter it…';

  @override
  String get inviteCancel => 'Cancel invite';

  @override
  String get inviteClosedTitle => 'This invite is closed';

  @override
  String get inviteClosedBody => 'It was used, cancelled or ran out. Nothing was shared.';

  @override
  String get inviteFresh => 'Start again';

  @override
  String confirmTitle(String name) {
    return 'Pair with $name?';
  }

  @override
  String get confirmBody =>
      'You’ll share your characters, your moments and replies, and when you sent them. Anyone looking at a phone may see its widget.';

  @override
  String get confirmNoLocation => 'No location, no last seen';

  @override
  String get confirmAnytime => 'Disconnect anytime';

  @override
  String get confirmYes => 'Confirm pairing';

  @override
  String get confirmNo => 'Decline';

  @override
  String confirmWaiting(String name) {
    return 'You said yes. Waiting for $name…';
  }

  @override
  String get you => 'You';

  @override
  String get togetherTitle => 'It’s you two!';

  @override
  String get togetherBody => 'This little window seat is yours now.';

  @override
  String get togetherHello => 'Send a first hello';

  @override
  String get statusAwake => 'Awake';

  @override
  String get statusSleeping => 'Sleeping';

  @override
  String get statusBusy => 'Busy';

  @override
  String get statusMissingYou => 'Missing you';

  @override
  String get statusFreeForCall => 'Free for a call';

  @override
  String get statusUnknown => 'Sharing a moment';

  @override
  String get statusNone => 'No moment shared';

  @override
  String get gestureMissYouToo => 'Miss you too';

  @override
  String get gestureHug => 'Hug';

  @override
  String get gestureKiss => 'Kiss';

  @override
  String get gestureFreeNow => 'Free now';

  @override
  String get gestureBusyNow => 'Busy now';

  @override
  String get sendMissYouToo => 'Miss you too';

  @override
  String get sendHug => 'Send a hug';

  @override
  String get sendKiss => 'Send a kiss';

  @override
  String get sendFreeNow => 'I’m free now';

  @override
  String get sendBusyNow => 'Busy right now';

  @override
  String receivedMissYouToo(String name) {
    return '$name misses you too';
  }

  @override
  String receivedHug(String name) {
    return '$name sent you a hug';
  }

  @override
  String receivedKiss(String name) {
    return '$name sent you a kiss';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name is free now';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name is busy right now';
  }

  @override
  String receivedUnknown(String name) {
    return '$name is thinking of you';
  }

  @override
  String sharedAt(String time) {
    return 'Shared at $time';
  }

  @override
  String freeUntil(String time) {
    return 'Free until $time';
  }

  @override
  String until(String time) {
    return 'Until $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Offline · last updated $time';
  }

  @override
  String replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String seePartner(String name) {
    return 'Send $name something';
  }

  @override
  String get shareMoment => 'Share a moment';

  @override
  String fromPartner(String name) {
    return 'From $name';
  }

  @override
  String get sent => 'Sent. It appears when their phone refreshes.';

  @override
  String get yourMoment => 'Your moment';

  @override
  String get howLong => 'How long?';

  @override
  String get clearMoment => 'Clear it';

  @override
  String get replaceHint => 'A new moment replaces the last one. A hug or kiss doesn’t.';

  @override
  String get editCharacter => 'Edit my character';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours', one: '1 hour');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get pausedBanner => 'Sharing is paused. Resume it in Settings.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetTitle => 'Your widget';

  @override
  String widgetBody(String name) {
    return '$name lives on your home screen. Their picture changes when your phone refreshes, which can take a while.';
  }

  @override
  String get widgetSmall => 'Add small widget';

  @override
  String get widgetMedium => 'Add wide widget';

  @override
  String get widgetManual => 'Touch and hold an empty spot on your home screen, choose Widgets, then find Moly.';

  @override
  String get widgetLater => 'Maybe later';

  @override
  String get widgetHide => 'Hide on this phone';

  @override
  String get widgetHideBody => 'The widget shows two hearts instead of your partner. You keep sharing as usual.';

  @override
  String get settingsPrivacy => 'Sharing';

  @override
  String get settingsPause => 'Pause sharing';

  @override
  String get settingsPauseBody =>
      'Takes back what you’re sharing now and stops new moments. Your partner just sees your character.';

  @override
  String get settingsWidget => 'Widget';

  @override
  String get settingsAccount => 'Account';

  @override
  String disconnect(String name) {
    return 'Disconnect from $name';
  }

  @override
  String disconnectTitle(String name) {
    return 'Disconnect from $name?';
  }

  @override
  String get disconnectBody =>
      'Sharing stops for both of you and shared moments are deleted. Their phone may show the last picture until it refreshes. Pairing again needs a new yes from both.';

  @override
  String get disconnectYes => 'Disconnect';

  @override
  String get logOut => 'Log out';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String get deleteBody =>
      'Your pairing ends at once for both of you, and you’re logged out everywhere. After 7 days your email address, your character and everything else are erased.\n\nChanged your mind? Sign in again before then and your account stays. You’d have to pair again.';

  @override
  String get deleteSendCode => 'Email me a code';

  @override
  String get deleteCodeSent => 'We sent a code to your email address. Enter it to delete your account.';

  @override
  String get deleteDone => 'Your account will be erased in 7 days. Sign in before then to keep it.';

  @override
  String get deleteCancelled => 'Welcome back! Your account stays.';

  @override
  String get errorOffline => 'You seem to be offline. Try again in a moment.';

  @override
  String get errorNotSent => 'Couldn’t share that. Nothing was sent, please try again.';

  @override
  String get errorCode => 'That code is wrong or has expired.';

  @override
  String get errorTooMany => 'That’s a lot of tries. Please wait a few minutes.';

  @override
  String get errorMail => 'We couldn’t send the email. Please try again soon.';

  @override
  String get errorInviteClosed => 'That code doesn’t work any more. Ask for a new one.';

  @override
  String get errorOwnInvite => 'That’s your own code. Send it to your partner.';

  @override
  String get errorAlreadyPaired => 'One of you is already paired with someone.';

  @override
  String get errorPaused => 'Sharing is paused. Resume it in Settings first.';

  @override
  String get errorMomentPassed => 'That moment has already passed.';

  @override
  String get errorStatusChanged => 'Your moment was changed on another phone. Have a look and try again.';

  @override
  String get errorOther => 'Something went wrong. Please try again.';
}
