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
  String get done => 'Done';

  @override
  String get settings => 'Settings';

  @override
  String get signUpTitle => 'Join Moly';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'We’ll email you a 6-digit code.';

  @override
  String get emailHelpMore => 'No password needed.';

  @override
  String get clear => 'Clear';

  @override
  String get emailInvalid => 'That doesn’t look like an email address.';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeTitle => 'Check your email';

  @override
  String get codeHelp => 'Enter the 6-digit code we sent to';

  @override
  String get codeMissing => 'Didn’t get a code?';

  @override
  String get codeResend => 'Resend code';

  @override
  String get codeChangeEmail => 'Change email address';

  @override
  String get nameTitle => 'What’s your name?';

  @override
  String get nameHelp => 'Choose the name your partner\nwill see on Moly.';

  @override
  String get nameLabel => 'First name or nickname';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'You can change this later.';

  @override
  String get nameSubmit => 'Create account';

  @override
  String stepOf(int step, int count) {
    return '$step of $count';
  }

  @override
  String get codeLabel => 'Verification code';

  @override
  String get codeSubmit => 'Verify email';

  @override
  String get codeAgain => 'Send a new code';

  @override
  String get codeResent => 'A new code is on its way';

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
  String get outfitSets => 'Patterned outfits';

  @override
  String get outfitSetsBody => 'They match the themes. Your partner sees what you wear.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number of $count';
  }

  @override
  String get characterSave => 'That’s me';

  @override
  String get pairTitle => 'Find each other';

  @override
  String get pairBody => 'Only for you two, once you both say yes.';

  @override
  String get pairCreate => 'Create an invite';

  @override
  String get pairHaveCode => 'I have a code';

  @override
  String get pairCodeLabel => 'Invite code';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Join';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'Your last pairing is ended on this phone. Keep Moly open until you’re online, so it ends for both of you.';

  @override
  String get needsPartnerTitle => 'You need a partner first';

  @override
  String get inviteTitle => 'Invite your person';

  @override
  String get inviteBody => 'Send them this code. It works once.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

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
      'You’ll share your characters, moments, replies and their times. Whoever sees your phone may see its widget.';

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
  String get statusBusy => 'I’m busy';

  @override
  String get statusMissingYou => 'Missing you';

  @override
  String get statusFreeForCall => 'Free for a call';

  @override
  String get statusUnknown => 'Sharing a moment';

  @override
  String get statusNone => 'No moment shared';

  @override
  String get sayAwake => 'I’m awake!';

  @override
  String get saySleeping => 'Good night';

  @override
  String get sayBusy => 'I’m busy';

  @override
  String get sayMissingYou => 'I miss you';

  @override
  String get sayFreeForCall => 'Free for a call?';

  @override
  String get sayOnMyWay => 'On my way!';

  @override
  String get sayTravelling => 'I’m travelling';

  @override
  String get sayNeedHug => 'I need a hug';

  @override
  String get sayLoveYou => 'I love you';

  @override
  String get sayEating => 'I’m eating';

  @override
  String get sayNone => 'No moments yet';

  @override
  String get sayHug => 'A hug for you!';

  @override
  String get sayHi => 'Hi!';

  @override
  String get sayKiss => 'A kiss for you!';

  @override
  String get sayMissYouToo => 'Miss you too!';

  @override
  String get sayFreeNow => 'I’m free now!';

  @override
  String get gestureMissYouToo => 'Miss you too';

  @override
  String get gestureHug => 'Hug';

  @override
  String get gestureHi => 'Hi';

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
  String get sendHi => 'Say hi';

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
  String receivedHi(String name) {
    return '$name says hi';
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
  String until(String time) {
    return 'Until $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Offline · last updated $time';
  }

  @override
  String sendLove(String name) {
    return 'Send $name some love';
  }

  @override
  String fromPartner(String name) {
    return 'From $name';
  }

  @override
  String sentTo(String name) {
    return 'Sent to $name';
  }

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
  String get widgetHide => 'Hide on this phone';

  @override
  String get settingsPrivacy => 'Sharing';

  @override
  String get noticeNews => 'Something new for you 💗';

  @override
  String get notices => 'Notifications';

  @override
  String noticesOn(String name) {
    return 'When $name thinks of you';
  }

  @override
  String get noticesOnBody => 'For “I miss you”, hugs and the like';

  @override
  String get noticesBlocked => 'Off in your phone’s settings. Tap to change it.';

  @override
  String get noticesDetail => 'Show what it says';

  @override
  String noticesAsk(String name) {
    return 'Know when $name thinks of you?';
  }

  @override
  String get noticesYes => 'Turn on';

  @override
  String get noticesNo => 'Not now';

  @override
  String get settingsPause => 'Pause sharing';

  @override
  String get settingsPauseBody =>
      'Takes back what you’re sharing now and stops new moments. Your partner just sees your character.';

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
  String get errorSlow => 'This is taking longer than usual, check your email';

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

  @override
  String get welcomeTitle => 'A little closer,\neven apart.';

  @override
  String get welcomeBody => 'Send a quiet “I miss you” straight to your partner’s Home Screen.';

  @override
  String get welcomeGuest => 'Continue as guest';

  @override
  String get welcomeStart => 'Create account';

  @override
  String get welcomeHaveAccount => 'Already have an account?';

  @override
  String get welcomeSignIn => 'Sign in';

  @override
  String get tabHome => 'Home';

  @override
  String get tabWidgets => 'Widgets';

  @override
  String get tabPersonalize => 'Personalize';

  @override
  String previewPartner(String name) {
    return '$name, your partner in this preview';
  }

  @override
  String previewWith(String name) {
    return 'Preview with $name';
  }

  @override
  String get previewNote => 'Nothing is sent.';

  @override
  String get previewNext => 'Try another';

  @override
  String get previewConnect => 'Connect with my partner';

  @override
  String get previewOnly => 'Preview only · Nothing sent';

  @override
  String get previewReset => 'Reset preview';

  @override
  String get previewExit => 'Exit preview';

  @override
  String get previewSettings => 'Preview';

  @override
  String get previewHelp => 'You’re looking around without an account. What you try stays on this phone.';

  @override
  String get previewContinue => 'Keep looking around';

  @override
  String get needsPartnerBody =>
      'This part needs the two of you. Invite your person, and your moments and hugs reach each other’s phones.';

  @override
  String get needsAccountTitle => 'Ready for the real thing?';

  @override
  String get needsAccountBody =>
      'Create an account or sign in, then invite your person. Nothing from the preview is sent.';

  @override
  String get explore => 'Look around first';

  @override
  String get keepLookTitle => 'Keep your preview look?';

  @override
  String get keepLookBody => 'You chose colors and a room while looking around. Use them for this account too?';

  @override
  String get keepLookYes => 'Keep them';

  @override
  String get keepLookNo => 'Start fresh';

  @override
  String get statusInMeeting => 'In a meeting';

  @override
  String get statusStudying => 'Studying';

  @override
  String get statusFocusing => 'Deep focus';

  @override
  String get statusOnMyWay => 'On my way';

  @override
  String get statusTravelling => 'Travelling';

  @override
  String get statusTakingBreak => 'Taking a break';

  @override
  String get statusNeedHug => 'Need a hug';

  @override
  String get statusThinkingOfYou => 'Thinking of you';

  @override
  String get statusLoveYou => 'Love you';

  @override
  String get statusEating => 'Eating';

  @override
  String get statusWorkingOut => 'Working out';

  @override
  String get statusWatching => 'Watching a show';

  @override
  String get statusGaming => 'Playing a game';

  @override
  String get statusUnwell => 'Not feeling well';

  @override
  String get agoNow => 'Just now';

  @override
  String agoSeconds(int count) {
    return '${count}s ago';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count mins ago', one: '1 min ago');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hrs ago', one: '1 hr ago');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Yesterday';

  @override
  String agoSecondsSpoken(int count) {
    return '$count seconds ago';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes ago', one: '1 minute ago');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours ago', one: '1 hour ago');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return '$time left';
  }

  @override
  String tomorrowAt(String time) {
    return 'tomorrow $time';
  }

  @override
  String get momentsTitle => 'Moments';

  @override
  String get groupTogether => 'Together';

  @override
  String get groupFocus => 'Focus';

  @override
  String get groupDaily => 'Every day';

  @override
  String get yourMoment => 'Your moment';

  @override
  String get shareMoment => 'Share a moment';

  @override
  String get firstMoment => 'Share your first moment';

  @override
  String get seeAll => 'See all';

  @override
  String get shareMissingYou => 'Miss you';

  @override
  String get shareFreeForCall => 'Free to call?';

  @override
  String get shareSleeping => 'Good night';

  @override
  String get shareWatching => 'Watching';

  @override
  String get shareUnwell => 'Unwell';

  @override
  String get nothingYet => 'No moments yet';

  @override
  String minutesShort(int count) {
    return '${count}m';
  }

  @override
  String hoursShort(int count) {
    return '${count}h';
  }

  @override
  String get howLong => 'For how long?';

  @override
  String get untilWhen => 'Until when?';

  @override
  String get custom => 'Custom';

  @override
  String get customMinutes => 'Minutes, from 5 to 1440';

  @override
  String visibleTo(String time, String name) {
    return 'Until $time · visible to $name';
  }

  @override
  String get share => 'Share';

  @override
  String addMinutes(int count) {
    return '+$count min';
  }

  @override
  String get changeEnd => 'Change end time';

  @override
  String get endNow => 'End now';

  @override
  String replaceTitle(String moment) {
    return 'Replace “$moment”?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'You can share one moment at a time. $name will see “$next” instead.';
  }

  @override
  String get replaceYes => 'Replace';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Moment ended';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Now until $time';
  }

  @override
  String get widgetsTitle => 'Widgets';

  @override
  String widgetsBody(String name) {
    return '$name on your home screen. The picture changes when your phone refreshes, which can take a while.';
  }

  @override
  String get widgetAdd => 'Add widget';

  @override
  String get widgetCustomize => 'Customize widget';

  @override
  String get widgetLater => 'Maybe later';

  @override
  String get widgetSmall => 'Small';

  @override
  String get widgetWide => 'Wide';

  @override
  String get widgetSize => 'Size';

  @override
  String get widgetColor => 'Color';

  @override
  String get widgetSignature => 'Original';

  @override
  String get widgetMatchApp => 'Match my app';

  @override
  String get widgetMatchMoment => 'Match moment';

  @override
  String get widgetOnHome => 'On your home screen';

  @override
  String get widgetNew => 'New widget';

  @override
  String get widgetDesign => 'Design';

  @override
  String widgetNumber(String design, String size) {
    return '$design · $size';
  }

  @override
  String get widgetUpdate => 'Update widget';

  @override
  String get widgetWhich => 'Which widget?';

  @override
  String get widgetAll => 'All of them';

  @override
  String get widgetApplied => 'Saved. Your widget is being redrawn.';

  @override
  String get widgetAsked => 'Your phone is asking whether to add it.';

  @override
  String get widgetPlaced => 'It’s on your home screen';

  @override
  String get widgetManual =>
      '1. Touch and hold an empty spot on your home screen.\n2. Tap Widgets and look for Moly.\n3. Drag a widget to where you want it.\nThen choose its design here.';

  @override
  String get widgetManualIos =>
      'Your widgets wear the look you choose here. To change just one, touch and hold it and tap Edit Widget.';

  @override
  String get widgetManualTitle => 'Add it yourself';

  @override
  String get widgetName => 'Show nickname';

  @override
  String get widgetDays => 'Show anniversary';

  @override
  String get widgetDaysBody => 'On the wide widget';

  @override
  String get widgetCalm => 'Less decoration';

  @override
  String get widgetHideBody => 'Every Moly widget shows a heart instead of your partner. You keep sharing as usual.';

  @override
  String widgetHint(String name) {
    return 'See $name without opening Moly.';
  }

  @override
  String get designPinkHeart => 'Pink Heart';

  @override
  String get designMoonlight => 'Moonlight';

  @override
  String get designBloom => 'Bloom';

  @override
  String get designPostcard => 'Postcard';

  @override
  String get designSimple => 'Simple';

  @override
  String get designWindowSeat => 'Window Seat';

  @override
  String get designLoveLetter => 'Love Letter';

  @override
  String get designStorybook => 'Storybook';

  @override
  String get designHeartLocket => 'Heart Locket';

  @override
  String get designNightGarden => 'Night Garden';

  @override
  String get personalizeTitle => 'Make it yours';

  @override
  String get personalizeBody => 'Only this phone changes. Your partner keeps their own look.';

  @override
  String get personalizeHint => 'Colors, rooms and postcards, just for this phone.';

  @override
  String get personalizeOpen => 'Personalize';

  @override
  String get previewHome => 'Home';

  @override
  String get previewPostcard => 'Postcard';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Themes';

  @override
  String get themeBlush => 'Blush';

  @override
  String get themeLavender => 'Lavender';

  @override
  String get themeSage => 'Sage';

  @override
  String get themeMidnight => 'Midnight';

  @override
  String get themePicnic => 'Peach Picnic';

  @override
  String get themeCafe => 'Rainy Café';

  @override
  String get themeRose => 'Rose Garden';

  @override
  String get themeStarglow => 'Starglow';

  @override
  String get themeCherry => 'Cherry Blossom';

  @override
  String get themeOcean => 'Ocean Breeze';

  @override
  String get themeAutumn => 'Autumn Letters';

  @override
  String get themeWinter => 'Winter Glow';

  @override
  String get frames => 'Postcards';

  @override
  String get framePaper => 'Paper';

  @override
  String get frameHeart => 'Hearts';

  @override
  String get framePearl => 'Pearl';

  @override
  String get frameRibbon => 'Ribbon';

  @override
  String get brightness => 'Light and dark';

  @override
  String get brightnessSystem => 'Like my phone';

  @override
  String get brightnessLight => 'Light';

  @override
  String get brightnessDark => 'Dark';

  @override
  String get rooms => 'Backgrounds';

  @override
  String get roomTheme => 'Theme’s room';

  @override
  String get roomDay => 'Moonlit room in the evening';

  @override
  String get roomDayBody => 'From 7 pm to 6 am, by this phone’s clock.';

  @override
  String get accent => 'Own accent color';

  @override
  String get accentNone => 'Theme’s color';

  @override
  String get accentUnfit => 'This color would be hard to read here. Try a darker or lighter one.';

  @override
  String get characters => 'Characters';

  @override
  String get charactersBody => 'Your own little self. Your partner sees it.';

  @override
  String get shortcuts => 'Shortcuts';

  @override
  String get shortcutsBody => 'These come first on Home. Drag to reorder, swipe left to remove.';

  @override
  String get shortcutAdd => 'Add shortcut';

  @override
  String get shortcutChange => 'Change shortcuts';

  @override
  String get shortcutRemove => 'Remove';

  @override
  String get shortcutPick => 'Pick your favorites';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count of $most places on Home';
  }

  @override
  String get ownTitle => 'Your own';

  @override
  String get ownNew => 'New';

  @override
  String get ownPage => 'Your own moment';

  @override
  String get ownPictures => 'Pictures';

  @override
  String get ownEmoji => 'Emoji';

  @override
  String get ownAnyEmoji => 'Any other emoji';

  @override
  String get ownHint => 'Cooking';

  @override
  String get ownMade => 'Pin it to Home or change the order.';

  @override
  String get ownDeleteBody => 'It goes from your Home too.';

  @override
  String get ownEdit => 'Edit moment';

  @override
  String get usualLength => 'Usual length';

  @override
  String get favoriteReply => 'Favorite reply';

  @override
  String get favoriteReplyNone => 'Whatever fits';

  @override
  String get presets => 'My looks';

  @override
  String presetsBody(int count, int limit) {
    return '$count of $limit saved';
  }

  @override
  String get presetSave => 'Save this look';

  @override
  String get presetName => 'Name';

  @override
  String get presetRename => 'Rename';

  @override
  String get presetDelete => 'Delete';

  @override
  String presetOptions(String name) {
    return 'Options for $name';
  }

  @override
  String presetLimit(int limit) {
    return 'You have $limit saved. A bigger plan has room for more.';
  }

  @override
  String get presetReadOnly => 'Kept from your earlier plan. You can use or delete it.';

  @override
  String get presetDeleteBody => 'Only this saved look goes. Moly stays as it looks now.';

  @override
  String presetDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get schedule => 'Timetable';

  @override
  String scheduleBody(int count) {
    return 'Change to a saved look at a time of day. Up to $count.';
  }

  @override
  String get scheduleActive =>
      'Your timetable is choosing the look right now. What you apply here shows once the timetable is empty.';

  @override
  String get scheduleAdd => 'Add a time';

  @override
  String get scheduleNeedsPreset => 'Save a look first';

  @override
  String get apply => 'Apply';

  @override
  String get applied => 'Saved on this phone';

  @override
  String get reset => 'Reset';

  @override
  String get resetTitle => 'Reset how Moly looks?';

  @override
  String get resetBody => 'Colors, room, postcard and shortcuts go back to the start. Your saved looks stay.';

  @override
  String includedIn(String plan) {
    return 'Included in $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'This look uses something from $plan. You can go on looking at it here.';
  }

  @override
  String get seePlans => 'See plans';

  @override
  String get plans => 'Plans';

  @override
  String get plansTitle => 'Choose what fits you two';

  @override
  String get plansBody =>
      'Everything that connects you is free, for both of you. Plans only add more ways to decorate.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Nothing to pay';

  @override
  String get planFreeBody => 'All moments, timers, replies, pairing and privacy. Both picture widgets.';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planYearly => 'Yearly';

  @override
  String planInstead(String price, String before) {
    return '$price, instead of $before for twelve single months';
  }

  @override
  String planSave(int percent) {
    return 'Save $percent%';
  }

  @override
  String get planOnce => 'Pay once, keep it';

  @override
  String planOncePrice(String price) {
    return '$price once';
  }

  @override
  String planPerMonth(String price) {
    return '$price a month';
  }

  @override
  String planPerYear(String price) {
    return '$price a year';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets widget designs, $themes themes, $rooms rooms';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits matching outfits, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(
      presets,
      locale: localeName,
      other: '$presets saved looks',
      one: '1 saved look',
    );
    return '$frames postcards, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Own accent color and a timetable for your looks';

  @override
  String get planLifetime => 'Everything in Pro, for good';

  @override
  String get planCovers => 'Covers both of you';

  @override
  String planAll(String plan) {
    return 'Everything in $plan';
  }

  @override
  String planMoreThemes(int count) {
    return '$count more themes, each with its own room';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames more postcards and $outfits patterned outfits';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count more widget designs';
  }

  @override
  String planMorePresets(int count) {
    return 'Up to $count saved looks';
  }

  @override
  String get planNoSubscription => 'One payment, no subscription';

  @override
  String get planWidgets => 'Widget designs';

  @override
  String get planCompare => 'Side by side';

  @override
  String get planCompareNote => 'Lifetime has everything that Pro has.';

  @override
  String get planRowMonth => 'Price a month';

  @override
  String get planRowYear => 'Price a year';

  @override
  String get planRowMoments => 'Moments, replies and pairing';

  @override
  String get planRowWidgets => 'Widget designs';

  @override
  String get planRowThemes => 'Themes and rooms';

  @override
  String get planRowFrames => 'Postcards';

  @override
  String get planRowPresets => 'Saved looks';

  @override
  String get planHas => 'yes';

  @override
  String get planHasNot => 'no';

  @override
  String get planOffShort => 'Not on sale yet. Prices may change.';

  @override
  String get planOpenPersonalize => 'Try it in Personalize';

  @override
  String get planCurrent => 'Your plan';

  @override
  String get planThroughPartner => 'Included through your partner';

  @override
  String get planPending => 'Your purchase is waiting for the store.';

  @override
  String get planGrace => 'Your store couldn’t renew. Your plan keeps working while it tries again.';

  @override
  String planCanceled(String date) {
    return 'Won’t renew. Yours until $date.';
  }

  @override
  String planUntil(String date) {
    return 'Renews on $date.';
  }

  @override
  String get planEnded => 'Your plan has ended. Your choices are kept and come back if you renew.';

  @override
  String planBuy(String plan) {
    return 'Get $plan';
  }

  @override
  String get planKeepFree => 'Keep using Free';

  @override
  String get planOff => 'Not on sale yet. You can already try every look in Personalize.';

  @override
  String get planTest => 'Test shop. No real money.';

  @override
  String planYours(String plan) {
    return '$plan is yours, for both of you';
  }

  @override
  String get planStoreClosed => 'The store couldn’t finish this. Please try again later.';

  @override
  String get planOtherStore =>
      'You already pay for a plan on another kind of phone. Please end it there too, or you pay twice.';

  @override
  String get planManage => 'Manage subscription';

  @override
  String get deleteSubscription => 'Your subscription doesn’t end with your account. Please end it in your store too.';

  @override
  String get planRestore => 'Restore purchases';

  @override
  String get planRestored => 'Your purchases are up to date';

  @override
  String get planNothing => 'No purchase found for this account';

  @override
  String get planTerms =>
      'Subscriptions renew until you cancel them in your store, at least a day before the next payment. Your purchase belongs to you. Your partner is included while you are paired.';

  @override
  String get planLifetimeNote =>
      'Already subscribed? Buying Lifetime doesn’t cancel a subscription. Please end it in your store.';

  @override
  String get planLifetimeRunning =>
      'You have a running subscription. Lifetime doesn’t cancel it, so please end it in your store too.';

  @override
  String get planNeedsAccount => 'Sign in first, so your plan belongs to you';

  @override
  String get planTestTitle => 'Test purchase';

  @override
  String planTestBody(String plan) {
    return 'This is a test server. $plan is switched on without paying.';
  }

  @override
  String get planPrivacy => 'We keep a reference to your purchase and its end date, no payment details.';

  @override
  String get settingsAppearance => 'Look and widgets';

  @override
  String get settingsAccessibility =>
      'Text size, contrast and reduced motion follow your phone’s settings. Moly’s colors keep enough contrast in every theme.';

  @override
  String get settingsLicences => 'Licences';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get legalTerms => 'Terms of Use';

  @override
  String get legalPrivacy => 'Privacy Policy';

  @override
  String legalVersion(String date) {
    return 'Version of $date';
  }

  @override
  String get legalKeep => 'Save or share a copy';

  @override
  String get legalDraft => 'This is a draft. The details in double brackets are still missing.';

  @override
  String agreeTerms(int age, String terms) {
    return 'I’m at least $age years old and agree to the $terms.';
  }

  @override
  String get agreeMissing => 'Please tick the box to go on';

  @override
  String get settingsAbout => 'About';

  @override
  String get language => 'Language';

  @override
  String get legalEnglish => 'This text is only in English.';

  @override
  String get guide => 'How Moly works';

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideNext => 'Next';

  @override
  String get guideHow => 'Show me how';

  @override
  String get guideOpen => 'Open Widgets';

  @override
  String get guideShareBody => 'One tap shows your partner how you are.';

  @override
  String get guideLove => 'Send some love';

  @override
  String get guideLoveBody => 'A hug, a kiss or just a hi.';

  @override
  String get guideHold => 'Touch and hold';

  @override
  String get guideHoldBody => 'An empty spot on your Home Screen.';

  @override
  String get guideEdit => 'Tap the brush';

  @override
  String get guideEditBody => 'On some iPhones it says Edit.';

  @override
  String get guideMenu => 'Tap Add Widget';

  @override
  String get guideMenuBody => 'It’s the first one.';

  @override
  String get guideFind => 'Look for Moly';

  @override
  String get guideFindBody => 'Type its name, then tap it.';

  @override
  String get guideSize => 'Pick a size';

  @override
  String get guideSizeBody => 'Swipe, then tap Add Widget.';

  @override
  String get guideAdd => 'Tap Add widget';

  @override
  String get guideAddBody => 'In Moly, under Widgets.';

  @override
  String get guideAsk => 'Add to home screen';

  @override
  String get guideAskBody => 'Your phone asks once. That’s all.';

  @override
  String get errorPlan => 'That isn’t in your plan.';

  @override
  String get togetherFor => 'Together for';

  @override
  String get togetherSinceToday => 'Together since today';

  @override
  String get today => 'today';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count years', one: '1 year');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '${days}d';
  }

  @override
  String yearsShort(int years) {
    return '${years}y';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '${years}y ${days}d';
  }

  @override
  String get anniversaryAdd => 'Add anniversary';

  @override
  String get anniversaryChange => 'Change the day';

  @override
  String get anniversaryToday => 'Happy anniversary';

  @override
  String get anniversaryTitle => 'When did you meet?';

  @override
  String anniversarySaved(String name) {
    return 'Saved for you and $name';
  }

  @override
  String get anniversaryRemoved => 'Your anniversary is removed';

  @override
  String get remove => 'Remove';

  @override
  String get save => 'Save';

  @override
  String get tabShop => 'Shop';

  @override
  String heartsNumber(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Hearts', one: '1 Heart');
    return '$_temp0';
  }

  @override
  String heartsBalanceSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Hearts', one: '1 Heart');
    return '$_temp0. Get more';
  }

  @override
  String get heartsYours => 'Your balance';

  @override
  String get heartsGet => 'Get Hearts';

  @override
  String get heartsHistory => 'History';

  @override
  String get heartsSample => 'Sample only. No real ads or payments.';

  @override
  String get streakTitle => 'Daily streak';

  @override
  String streakDays(int days) {
    return '$days-day streak';
  }

  @override
  String streakInARow(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: '$days days in a row!', one: 'Day one!');
    return '$_temp0';
  }

  @override
  String get streakBack => 'Welcome back';

  @override
  String streakToday(int count) {
    return '+$count Hearts today';
  }

  @override
  String streakEarned(int count) {
    return 'You earned $count Hearts today.';
  }

  @override
  String streakBest(int days) {
    return 'Your best: $days days';
  }

  @override
  String get streakWeek => 'Your week';

  @override
  String streakDay(int day) {
    return 'Day $day of 7';
  }

  @override
  String streakBonus(int count) {
    return '$count bonus Hearts on day 7';
  }

  @override
  String streakBonusDone(int count) {
    return '$count bonus Hearts are yours';
  }

  @override
  String get streakNow => 'Today';

  @override
  String heartsPlus(int count) {
    return '+$count Hearts';
  }

  @override
  String get streakShow => 'My streak on Home';

  @override
  String streakMore(int days, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days to $count extra Hearts',
      one: 'One more day to $count extra Hearts',
    );
    return '$_temp0';
  }

  @override
  String streakWhole(int count) {
    return 'A whole week! $count extra Hearts for you';
  }

  @override
  String get collect => 'Collect';

  @override
  String collectHearts(int count) {
    return 'Collect $count Hearts';
  }

  @override
  String collectReady(int count) {
    return '$count to collect';
  }

  @override
  String get sounds => 'Sounds';

  @override
  String get heartsExplore => 'Explore';

  @override
  String get shopAbout => 'Avatars and extras';

  @override
  String get achievements => 'Achievements';

  @override
  String achievementsDone(int done, int all) {
    return '$done of $all unlocked';
  }

  @override
  String get achievementsBody => 'Small moments worth celebrating.';

  @override
  String achievedOn(String date) {
    return 'Earned on $date';
  }

  @override
  String get achieveHello => 'First hello';

  @override
  String get achieveHelloBody => 'Share your first moment.';

  @override
  String get achieveHugs => 'Warm wishes';

  @override
  String achieveHugsBody(int count) {
    return 'Send a hug on $count days.';
  }

  @override
  String get achieveWeek => 'One sweet week';

  @override
  String achieveWeekBody(int count) {
    return 'Come by $count days in a row.';
  }

  @override
  String get achieveNights => 'Night owl';

  @override
  String achieveNightsBody(int count) {
    return 'Say good night on $count days.';
  }

  @override
  String get achieveClose => 'Close at heart';

  @override
  String achieveCloseBody(int count) {
    return 'Share $count moments.';
  }

  @override
  String get achieveCloseNote => 'Each kind counts once a day.';

  @override
  String get shopAvatars => 'Avatars';

  @override
  String get shopExtras => 'Extras';

  @override
  String get shopHearts => 'Hearts';

  @override
  String get shopPickLook => 'Pick a new look';

  @override
  String get shopFinishing => 'Finishing touches';

  @override
  String get collection => 'My collection';

  @override
  String get collectionEmpty => 'What you unlock waits here.';

  @override
  String get toShop => 'To the shop';

  @override
  String get itemAvatar => 'Avatar';

  @override
  String get itemExtra => 'Extra';

  @override
  String get itemBunny => 'Berry Bunny';

  @override
  String get itemMoon => 'Moonbeam';

  @override
  String get itemCocoa => 'Cocoa Bear';

  @override
  String get itemTulip => 'Tulip Days';

  @override
  String get itemBow => 'Sweetheart';

  @override
  String get itemEarmuffs => 'Starry Fluff';

  @override
  String get itemOwned => 'Yours';

  @override
  String get itemWorn => 'Wearing';

  @override
  String get itemWear => 'Wear it';

  @override
  String get itemTakeOff => 'Take it off';

  @override
  String itemHood(String name) {
    return 'Doesn’t go with $name';
  }

  @override
  String get unlockAfter => 'After unlocking';

  @override
  String get unlockMissing => 'Still needed';

  @override
  String unlockFor(int count) {
    return 'Unlock for $count Hearts';
  }

  @override
  String get unlockLater => 'Maybe later';

  @override
  String get unlockFree => 'Free ways to earn';

  @override
  String get unlocked => 'Unlocked!';

  @override
  String unlockedLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Hearts left', one: '1 Heart left');
    return '$_temp0';
  }

  @override
  String get unlockedLater => 'Later';

  @override
  String get wornSample => 'Sample only: you look the same on Home';

  @override
  String get heartsSignIn => 'Hearts belong to an account. Sign in first.';

  @override
  String get adTitle => 'Watch an ad';

  @override
  String adRule(int minutes, int count) {
    return 'Every $minutes min · Up to $count a day';
  }

  @override
  String adWatch(int count) {
    return 'Watch ad for $count Hearts';
  }

  @override
  String adIn(int minutes) {
    return 'Available in $minutes min';
  }

  @override
  String get adFull => 'See you tomorrow';

  @override
  String get adNone => 'No ad right now';

  @override
  String get adChecking => 'On its way…';

  @override
  String get adChoices => 'Ad choices';

  @override
  String get adLate => 'Your Hearts are on their way';

  @override
  String get adSkipped => 'Closed early. No Hearts this time';

  @override
  String get adSample => 'A pretend ad';

  @override
  String get adClose => 'Close ad';

  @override
  String get shopSoon => 'Opens soon';

  @override
  String get historyEmpty => 'Your first Hearts will stand here.';

  @override
  String get historyEarlier => 'Earlier';

  @override
  String get heartsBuy => 'Buy Hearts';

  @override
  String get soon => 'Soon';

  @override
  String get packsSoon => 'Heart packs open soon';

  @override
  String get adSoon => 'Ads for Hearts open soon';

  @override
  String get packsOnce => 'One-time purchases. Hearts never expire.';

  @override
  String packSure(String price) {
    return 'A pretend purchase. $price is a sample price, and nobody pays.';
  }

  @override
  String get packBuy => 'Pretend to buy';

  @override
  String get packWaits => 'Waiting for the payment';

  @override
  String get errorPrice => 'The price has just changed. Have another look.';

  @override
  String get errorHearts => 'You don’t have enough Hearts for that.';

  @override
  String get offlineShort => 'You’re offline';

  @override
  String get reasonVisit => 'Daily visit';

  @override
  String get reasonWeek => 'A whole week';

  @override
  String get reasonPack => 'Heart pack';

  @override
  String get reasonRefund => 'Refund';

  @override
  String get reasonSample => 'Sample Hearts';

  @override
  String get refundBelow => 'A refund took back Hearts you had already spent.';

  @override
  String deleteHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your $count Hearts and everything you unlocked go with it.',
      one: 'Your 1 Heart and everything you unlocked go with it.',
    );
    return '$_temp0';
  }

  @override
  String get sampleTry => 'Try states';

  @override
  String get sampleNextDay => 'Come back tomorrow';

  @override
  String get sampleMissDay => 'Miss a day';

  @override
  String get sampleSkipPause => 'Skip the 30 minutes';

  @override
  String get sampleNoAds => 'No ad available: on or off';

  @override
  String get sampleSlow => 'Payment has to wait: on or off';

  @override
  String get sampleSettle => 'The payment arrives';

  @override
  String get sampleRefund => 'Refund the last pack';

  @override
  String get sampleSpend => 'Spend almost everything';

  @override
  String get sampleReset => 'Start over';

  @override
  String get errorLimit => 'A moment can last 24 hours at most.';

  @override
  String get errorEnd => 'That time has already passed.';

  @override
  String get errorBillingOff => 'Buying isn’t switched on yet.';

  @override
  String get errorPurchase => 'We couldn’t confirm that purchase. Nothing has changed.';

  @override
  String get widgetDescription =>
      'Your partner’s character and the moment they shared. Updates when your phone refreshes.';

  @override
  String get widgetOpen => 'Open Moly';

  @override
  String get hugSent => 'Hug sent';

  @override
  String get hiSent => 'Hi sent';

  @override
  String sharedAt(String time) {
    return 'Shared $time';
  }

  @override
  String togetherDays(int days) {
    return '${days}d together';
  }

  @override
  String togetherYears(int years) {
    return '${years}y together';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '${years}y ${days}d together';
  }

  @override
  String get agoAfter => ' ago';

  @override
  String get widgetAsChosen => 'As chosen in Moly';

  @override
  String get widgetLook => 'Look';

  @override
  String get widgetLookBody => 'Choose a design and colors for this widget.';
}
