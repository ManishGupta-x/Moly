import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'strings_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Moly'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Little moments of love.'**
  String get tagline;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A little closer.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Leave a quiet sign on each other’s home screen.'**
  String get welcomeBody;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Create your character'**
  String get welcomeStart;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeSignIn;

  /// No description provided for @welcomePromise.
  ///
  /// In en, this message translates to:
  /// **'You choose what to share. Updates appear when your phones refresh.'**
  String get welcomePromise;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s get started'**
  String get signUpTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHelp.
  ///
  /// In en, this message translates to:
  /// **'We’ll send you a 6-digit code. No password needed.'**
  String get emailHelp;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn’t look like an email address.'**
  String get emailInvalid;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get codeTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}.'**
  String codeSentTo(String email);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// No description provided for @codeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get codeSubmit;

  /// No description provided for @codeAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get codeAgain;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get codeResent;

  /// No description provided for @characterTitle.
  ///
  /// In en, this message translates to:
  /// **'Your little self'**
  String get characterTitle;

  /// No description provided for @characterHint.
  ///
  /// In en, this message translates to:
  /// **'This is how you’ll look on their phone.'**
  String get characterHint;

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @nicknameMissing.
  ///
  /// In en, this message translates to:
  /// **'What does your partner call you?'**
  String get nicknameMissing;

  /// No description provided for @optionBase.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get optionBase;

  /// No description provided for @optionSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get optionSkin;

  /// No description provided for @optionHairColor.
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get optionHairColor;

  /// No description provided for @optionOutfitColor.
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get optionOutfitColor;

  /// No description provided for @choiceLabel.
  ///
  /// In en, this message translates to:
  /// **'{option} {number} of {count}'**
  String choiceLabel(String option, int number, int count);

  /// No description provided for @characterSave.
  ///
  /// In en, this message translates to:
  /// **'That’s me'**
  String get characterSave;

  /// No description provided for @pairTitle.
  ///
  /// In en, this message translates to:
  /// **'Find each other'**
  String get pairTitle;

  /// No description provided for @pairBody.
  ///
  /// In en, this message translates to:
  /// **'Moly is only for the two of you. Pairing needs a yes from both.'**
  String get pairBody;

  /// No description provided for @pairCreate.
  ///
  /// In en, this message translates to:
  /// **'Create an invite'**
  String get pairCreate;

  /// No description provided for @pairHaveCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code'**
  String get pairHaveCode;

  /// No description provided for @pairCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get pairCodeLabel;

  /// No description provided for @pairCodeJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get pairCodeJoin;

  /// No description provided for @disconnectPending.
  ///
  /// In en, this message translates to:
  /// **'Your last pairing is ended on this phone. Keep Moly open until you’re online, so it ends for both of you.'**
  String get disconnectPending;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore Moly first'**
  String get explore;

  /// No description provided for @exploreNote.
  ///
  /// In en, this message translates to:
  /// **'You’re just looking around. {name} is a sample partner, so nothing is sent.'**
  String exploreNote(String name);

  /// No description provided for @exploreNext.
  ///
  /// In en, this message translates to:
  /// **'Next moment'**
  String get exploreNext;

  /// No description provided for @exploreKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep exploring'**
  String get exploreKeep;

  /// No description provided for @needsPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'You need a partner first'**
  String get needsPartnerTitle;

  /// No description provided for @needsPartnerBody.
  ///
  /// In en, this message translates to:
  /// **'This was only a preview. Invite your person, and your moments, hugs and kisses go to each other’s phones.'**
  String get needsPartnerBody;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your person'**
  String get inviteTitle;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Share this code. It works once, for 15 minutes.'**
  String get inviteBody;

  /// No description provided for @inviteCodeSpoken.
  ///
  /// In en, this message translates to:
  /// **'Invite code {code}'**
  String inviteCodeSpoken(String code);

  /// No description provided for @inviteShare.
  ///
  /// In en, this message translates to:
  /// **'Share the code'**
  String get inviteShare;

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'I made a tiny me for your home screen. Want to pair up on Moly? My code is {code}'**
  String inviteShareText(String code);

  /// No description provided for @inviteWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your person to enter it…'**
  String get inviteWaiting;

  /// No description provided for @inviteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel invite'**
  String get inviteCancel;

  /// No description provided for @inviteClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'This invite is closed'**
  String get inviteClosedTitle;

  /// No description provided for @inviteClosedBody.
  ///
  /// In en, this message translates to:
  /// **'It was used, cancelled or ran out. Nothing was shared.'**
  String get inviteClosedBody;

  /// No description provided for @inviteFresh.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get inviteFresh;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with {name}?'**
  String confirmTitle(String name);

  /// No description provided for @confirmBody.
  ///
  /// In en, this message translates to:
  /// **'You’ll share your characters, your moments and replies, and when you sent them. Anyone looking at a phone may see its widget.'**
  String get confirmBody;

  /// No description provided for @confirmNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location, no last seen'**
  String get confirmNoLocation;

  /// No description provided for @confirmAnytime.
  ///
  /// In en, this message translates to:
  /// **'Disconnect anytime'**
  String get confirmAnytime;

  /// No description provided for @confirmYes.
  ///
  /// In en, this message translates to:
  /// **'Confirm pairing'**
  String get confirmYes;

  /// No description provided for @confirmNo.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get confirmNo;

  /// No description provided for @confirmWaiting.
  ///
  /// In en, this message translates to:
  /// **'You said yes. Waiting for {name}…'**
  String confirmWaiting(String name);

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @togetherTitle.
  ///
  /// In en, this message translates to:
  /// **'It’s you two!'**
  String get togetherTitle;

  /// No description provided for @togetherBody.
  ///
  /// In en, this message translates to:
  /// **'This little window seat is yours now.'**
  String get togetherBody;

  /// No description provided for @togetherHello.
  ///
  /// In en, this message translates to:
  /// **'Send a first hello'**
  String get togetherHello;

  /// No description provided for @statusAwake.
  ///
  /// In en, this message translates to:
  /// **'Awake'**
  String get statusAwake;

  /// No description provided for @statusSleeping.
  ///
  /// In en, this message translates to:
  /// **'Sleeping'**
  String get statusSleeping;

  /// No description provided for @statusBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get statusBusy;

  /// No description provided for @statusMissingYou.
  ///
  /// In en, this message translates to:
  /// **'Missing you'**
  String get statusMissingYou;

  /// No description provided for @statusFreeForCall.
  ///
  /// In en, this message translates to:
  /// **'Free for a call'**
  String get statusFreeForCall;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Sharing a moment'**
  String get statusUnknown;

  /// No description provided for @statusNone.
  ///
  /// In en, this message translates to:
  /// **'No moment shared'**
  String get statusNone;

  /// No description provided for @gestureMissYouToo.
  ///
  /// In en, this message translates to:
  /// **'Miss you too'**
  String get gestureMissYouToo;

  /// No description provided for @gestureHug.
  ///
  /// In en, this message translates to:
  /// **'Hug'**
  String get gestureHug;

  /// No description provided for @gestureKiss.
  ///
  /// In en, this message translates to:
  /// **'Kiss'**
  String get gestureKiss;

  /// No description provided for @gestureFreeNow.
  ///
  /// In en, this message translates to:
  /// **'Free now'**
  String get gestureFreeNow;

  /// No description provided for @gestureBusyNow.
  ///
  /// In en, this message translates to:
  /// **'Busy now'**
  String get gestureBusyNow;

  /// No description provided for @sendMissYouToo.
  ///
  /// In en, this message translates to:
  /// **'Miss you too'**
  String get sendMissYouToo;

  /// No description provided for @sendHug.
  ///
  /// In en, this message translates to:
  /// **'Send a hug'**
  String get sendHug;

  /// No description provided for @sendKiss.
  ///
  /// In en, this message translates to:
  /// **'Send a kiss'**
  String get sendKiss;

  /// No description provided for @sendFreeNow.
  ///
  /// In en, this message translates to:
  /// **'I’m free now'**
  String get sendFreeNow;

  /// No description provided for @sendBusyNow.
  ///
  /// In en, this message translates to:
  /// **'Busy right now'**
  String get sendBusyNow;

  /// No description provided for @receivedMissYouToo.
  ///
  /// In en, this message translates to:
  /// **'{name} misses you too'**
  String receivedMissYouToo(String name);

  /// No description provided for @receivedHug.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a hug'**
  String receivedHug(String name);

  /// No description provided for @receivedKiss.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a kiss'**
  String receivedKiss(String name);

  /// No description provided for @receivedFreeNow.
  ///
  /// In en, this message translates to:
  /// **'{name} is free now'**
  String receivedFreeNow(String name);

  /// No description provided for @receivedBusyNow.
  ///
  /// In en, this message translates to:
  /// **'{name} is busy right now'**
  String receivedBusyNow(String name);

  /// No description provided for @receivedUnknown.
  ///
  /// In en, this message translates to:
  /// **'{name} is thinking of you'**
  String receivedUnknown(String name);

  /// No description provided for @sharedAt.
  ///
  /// In en, this message translates to:
  /// **'Shared at {time}'**
  String sharedAt(String time);

  /// No description provided for @freeUntil.
  ///
  /// In en, this message translates to:
  /// **'Free until {time}'**
  String freeUntil(String time);

  /// No description provided for @until.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String until(String time);

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Offline · last updated {time}'**
  String lastUpdated(String time);

  /// No description provided for @replyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String replyTo(String name);

  /// No description provided for @seePartner.
  ///
  /// In en, this message translates to:
  /// **'Send {name} something'**
  String seePartner(String name);

  /// No description provided for @shareMoment.
  ///
  /// In en, this message translates to:
  /// **'Share a moment'**
  String get shareMoment;

  /// No description provided for @fromPartner.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String fromPartner(String name);

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent. It appears when their phone refreshes.'**
  String get sent;

  /// No description provided for @yourMoment.
  ///
  /// In en, this message translates to:
  /// **'Your moment'**
  String get yourMoment;

  /// No description provided for @howLong.
  ///
  /// In en, this message translates to:
  /// **'How long?'**
  String get howLong;

  /// No description provided for @clearMoment.
  ///
  /// In en, this message translates to:
  /// **'Clear it'**
  String get clearMoment;

  /// No description provided for @replaceHint.
  ///
  /// In en, this message translates to:
  /// **'A new moment replaces the last one. A hug or kiss doesn’t.'**
  String get replaceHint;

  /// No description provided for @editCharacter.
  ///
  /// In en, this message translates to:
  /// **'Edit my character'**
  String get editCharacter;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 hour} other{{count} hours}}'**
  String hours(int count);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @pausedBanner.
  ///
  /// In en, this message translates to:
  /// **'Sharing is paused. Resume it in Settings.'**
  String get pausedBanner;

  /// No description provided for @personSpoken.
  ///
  /// In en, this message translates to:
  /// **'{name}. {status}. {when}'**
  String personSpoken(String name, String status, String when);

  /// No description provided for @widgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your widget'**
  String get widgetTitle;

  /// No description provided for @widgetBody.
  ///
  /// In en, this message translates to:
  /// **'{name} lives on your home screen. Their picture changes when your phone refreshes, which can take a while.'**
  String widgetBody(String name);

  /// No description provided for @widgetSmall.
  ///
  /// In en, this message translates to:
  /// **'Add small widget'**
  String get widgetSmall;

  /// No description provided for @widgetMedium.
  ///
  /// In en, this message translates to:
  /// **'Add wide widget'**
  String get widgetMedium;

  /// No description provided for @widgetManual.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold an empty spot on your home screen, choose Widgets, then find Moly.'**
  String get widgetManual;

  /// No description provided for @widgetLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get widgetLater;

  /// No description provided for @widgetHide.
  ///
  /// In en, this message translates to:
  /// **'Hide on this phone'**
  String get widgetHide;

  /// No description provided for @widgetHideBody.
  ///
  /// In en, this message translates to:
  /// **'The widget shows two hearts instead of your partner. You keep sharing as usual.'**
  String get widgetHideBody;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get settingsPrivacy;

  /// No description provided for @settingsPause.
  ///
  /// In en, this message translates to:
  /// **'Pause sharing'**
  String get settingsPause;

  /// No description provided for @settingsPauseBody.
  ///
  /// In en, this message translates to:
  /// **'Takes back what you’re sharing now and stops new moments. Your partner just sees your character.'**
  String get settingsPauseBody;

  /// No description provided for @settingsWidget.
  ///
  /// In en, this message translates to:
  /// **'Widget'**
  String get settingsWidget;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect from {name}'**
  String disconnect(String name);

  /// No description provided for @disconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect from {name}?'**
  String disconnectTitle(String name);

  /// No description provided for @disconnectBody.
  ///
  /// In en, this message translates to:
  /// **'Sharing stops for both of you and shared moments are deleted. Their phone may show the last picture until it refreshes. Pairing again needs a new yes from both.'**
  String get disconnectBody;

  /// No description provided for @disconnectYes.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectYes;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your pairing ends at once for both of you, and you’re logged out everywhere. After 7 days your email address, your character and everything else are erased.\n\nChanged your mind? Sign in again before then and your account stays. You’d have to pair again.'**
  String get deleteBody;

  /// No description provided for @deleteSendCode.
  ///
  /// In en, this message translates to:
  /// **'Email me a code'**
  String get deleteSendCode;

  /// No description provided for @deleteCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to your email address. Enter it to delete your account.'**
  String get deleteCodeSent;

  /// No description provided for @deleteDone.
  ///
  /// In en, this message translates to:
  /// **'Your account will be erased in 7 days. Sign in before then to keep it.'**
  String get deleteDone;

  /// No description provided for @deleteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! Your account stays.'**
  String get deleteCancelled;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You seem to be offline. Try again in a moment.'**
  String get errorOffline;

  /// No description provided for @errorNotSent.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t share that. Nothing was sent, please try again.'**
  String get errorNotSent;

  /// No description provided for @errorCode.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired.'**
  String get errorCode;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'That’s a lot of tries. Please wait a few minutes.'**
  String get errorTooMany;

  /// No description provided for @errorMail.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t send the email. Please try again soon.'**
  String get errorMail;

  /// No description provided for @errorInviteClosed.
  ///
  /// In en, this message translates to:
  /// **'That code doesn’t work any more. Ask for a new one.'**
  String get errorInviteClosed;

  /// No description provided for @errorOwnInvite.
  ///
  /// In en, this message translates to:
  /// **'That’s your own code. Send it to your partner.'**
  String get errorOwnInvite;

  /// No description provided for @errorAlreadyPaired.
  ///
  /// In en, this message translates to:
  /// **'One of you is already paired with someone.'**
  String get errorAlreadyPaired;

  /// No description provided for @errorPaused.
  ///
  /// In en, this message translates to:
  /// **'Sharing is paused. Resume it in Settings first.'**
  String get errorPaused;

  /// No description provided for @errorMomentPassed.
  ///
  /// In en, this message translates to:
  /// **'That moment has already passed.'**
  String get errorMomentPassed;

  /// No description provided for @errorStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Your moment was changed on another phone. Have a look and try again.'**
  String get errorStatusChanged;

  /// No description provided for @errorOther.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorOther;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return StringsEn();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
