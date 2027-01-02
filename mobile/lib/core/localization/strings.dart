import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'strings_ar.dart';
import 'strings_de.dart';
import 'strings_en.dart';
import 'strings_es.dart';
import 'strings_fr.dart';
import 'strings_hi.dart';
import 'strings_id.dart';
import 'strings_it.dart';
import 'strings_ja.dart';
import 'strings_ko.dart';
import 'strings_pt.dart';
import 'strings_ru.dart';
import 'strings_tr.dart';
import 'strings_zh.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
  ];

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

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Moly'**
  String get signUpTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @emailHelp.
  ///
  /// In en, this message translates to:
  /// **'We’ll email you a 6-digit code.'**
  String get emailHelp;

  /// No description provided for @emailHelpMore.
  ///
  /// In en, this message translates to:
  /// **'No password needed.'**
  String get emailHelpMore;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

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

  /// No description provided for @codeHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to'**
  String get codeHelp;

  /// No description provided for @codeMissing.
  ///
  /// In en, this message translates to:
  /// **'Didn’t get a code?'**
  String get codeMissing;

  /// No description provided for @codeResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get codeResend;

  /// No description provided for @codeChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email address'**
  String get codeChangeEmail;

  /// No description provided for @nameTitle.
  ///
  /// In en, this message translates to:
  /// **'What’s your name?'**
  String get nameTitle;

  /// No description provided for @nameHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose the name your partner\nwill see on Moly.'**
  String get nameHelp;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name or nickname'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Alex'**
  String get nameHint;

  /// No description provided for @nameLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this later.'**
  String get nameLater;

  /// No description provided for @nameSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get nameSubmit;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {count}'**
  String stepOf(int step, int count);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get codeLabel;

  /// No description provided for @codeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get codeSubmit;

  /// No description provided for @codeAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get codeAgain;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way'**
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

  /// No description provided for @outfitSets.
  ///
  /// In en, this message translates to:
  /// **'Patterned outfits'**
  String get outfitSets;

  /// No description provided for @outfitSetsBody.
  ///
  /// In en, this message translates to:
  /// **'They match the themes. Your partner sees what you wear.'**
  String get outfitSetsBody;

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
  /// **'Only for you two, once you both say yes.'**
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

  /// No description provided for @pairCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your code'**
  String get pairCodeTitle;

  /// No description provided for @pairCodeJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get pairCodeJoin;

  /// No description provided for @pairPlace.
  ///
  /// In en, this message translates to:
  /// **'Your person'**
  String get pairPlace;

  /// No description provided for @disconnectPending.
  ///
  /// In en, this message translates to:
  /// **'Your last pairing is ended on this phone. Keep Moly open until you’re online, so it ends for both of you.'**
  String get disconnectPending;

  /// No description provided for @needsPartnerTitle.
  ///
  /// In en, this message translates to:
  /// **'You need a partner first'**
  String get needsPartnerTitle;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your person'**
  String get inviteTitle;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Send them this code. It works once.'**
  String get inviteBody;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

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
  /// **'You’ll share your characters, moments, replies and their times. Whoever sees your phone may see its widget.'**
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
  /// **'I’m busy'**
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

  /// No description provided for @sayAwake.
  ///
  /// In en, this message translates to:
  /// **'I’m awake!'**
  String get sayAwake;

  /// No description provided for @saySleeping.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get saySleeping;

  /// No description provided for @sayBusy.
  ///
  /// In en, this message translates to:
  /// **'I’m busy'**
  String get sayBusy;

  /// No description provided for @sayMissingYou.
  ///
  /// In en, this message translates to:
  /// **'I miss you'**
  String get sayMissingYou;

  /// No description provided for @sayFreeForCall.
  ///
  /// In en, this message translates to:
  /// **'Free for a call?'**
  String get sayFreeForCall;

  /// No description provided for @sayOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'On my way!'**
  String get sayOnMyWay;

  /// No description provided for @sayTravelling.
  ///
  /// In en, this message translates to:
  /// **'I’m travelling'**
  String get sayTravelling;

  /// No description provided for @sayNeedHug.
  ///
  /// In en, this message translates to:
  /// **'I need a hug'**
  String get sayNeedHug;

  /// No description provided for @sayLoveYou.
  ///
  /// In en, this message translates to:
  /// **'I love you'**
  String get sayLoveYou;

  /// No description provided for @sayEating.
  ///
  /// In en, this message translates to:
  /// **'I’m eating'**
  String get sayEating;

  /// No description provided for @sayNone.
  ///
  /// In en, this message translates to:
  /// **'No moments yet'**
  String get sayNone;

  /// No description provided for @sayHug.
  ///
  /// In en, this message translates to:
  /// **'A hug for you!'**
  String get sayHug;

  /// No description provided for @sayHi.
  ///
  /// In en, this message translates to:
  /// **'Hi!'**
  String get sayHi;

  /// No description provided for @sayKiss.
  ///
  /// In en, this message translates to:
  /// **'A kiss for you!'**
  String get sayKiss;

  /// No description provided for @sayMissYouToo.
  ///
  /// In en, this message translates to:
  /// **'Miss you too!'**
  String get sayMissYouToo;

  /// No description provided for @sayFreeNow.
  ///
  /// In en, this message translates to:
  /// **'I’m free now!'**
  String get sayFreeNow;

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

  /// No description provided for @gestureHi.
  ///
  /// In en, this message translates to:
  /// **'Hi'**
  String get gestureHi;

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

  /// No description provided for @sendHi.
  ///
  /// In en, this message translates to:
  /// **'Say hi'**
  String get sendHi;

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

  /// No description provided for @receivedHi.
  ///
  /// In en, this message translates to:
  /// **'{name} says hi'**
  String receivedHi(String name);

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

  /// No description provided for @sendLove.
  ///
  /// In en, this message translates to:
  /// **'Send {name} some love'**
  String sendLove(String name);

  /// No description provided for @fromPartner.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String fromPartner(String name);

  /// No description provided for @sentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}'**
  String sentTo(String name);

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

  /// No description provided for @widgetHide.
  ///
  /// In en, this message translates to:
  /// **'Hide on this phone'**
  String get widgetHide;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get settingsPrivacy;

  /// A notification that names nobody and nothing
  ///
  /// In en, this message translates to:
  /// **'Something new for you 💗'**
  String get noticeNews;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notices;

  /// No description provided for @noticesOn.
  ///
  /// In en, this message translates to:
  /// **'When {name} thinks of you'**
  String noticesOn(String name);

  /// No description provided for @noticesOnBody.
  ///
  /// In en, this message translates to:
  /// **'For “I miss you”, hugs and the like'**
  String get noticesOnBody;

  /// No description provided for @noticesBlocked.
  ///
  /// In en, this message translates to:
  /// **'Off in your phone’s settings. Tap to change it.'**
  String get noticesBlocked;

  /// No description provided for @noticesDetail.
  ///
  /// In en, this message translates to:
  /// **'Show what it says'**
  String get noticesDetail;

  /// No description provided for @noticesAsk.
  ///
  /// In en, this message translates to:
  /// **'Know when {name} thinks of you?'**
  String noticesAsk(String name);

  /// No description provided for @noticesYes.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get noticesYes;

  /// No description provided for @noticesNo.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get noticesNo;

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

  /// No description provided for @errorSlow.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual, check your email'**
  String get errorSlow;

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

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A little closer,\neven apart.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Send a quiet “I miss you” straight to your partner’s Home Screen.'**
  String get welcomeBody;

  /// No description provided for @welcomeGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get welcomeGuest;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get welcomeStart;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get welcomeSignIn;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabWidgets.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get tabWidgets;

  /// No description provided for @tabPersonalize.
  ///
  /// In en, this message translates to:
  /// **'Personalize'**
  String get tabPersonalize;

  /// No description provided for @previewPartner.
  ///
  /// In en, this message translates to:
  /// **'{name}, your partner in this preview'**
  String previewPartner(String name);

  /// No description provided for @previewWith.
  ///
  /// In en, this message translates to:
  /// **'Preview with {name}'**
  String previewWith(String name);

  /// No description provided for @previewNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent.'**
  String get previewNote;

  /// No description provided for @previewNext.
  ///
  /// In en, this message translates to:
  /// **'Try another'**
  String get previewNext;

  /// No description provided for @previewConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect with my partner'**
  String get previewConnect;

  /// No description provided for @previewOnly.
  ///
  /// In en, this message translates to:
  /// **'Preview only · Nothing sent'**
  String get previewOnly;

  /// No description provided for @previewReset.
  ///
  /// In en, this message translates to:
  /// **'Reset preview'**
  String get previewReset;

  /// No description provided for @previewExit.
  ///
  /// In en, this message translates to:
  /// **'Exit preview'**
  String get previewExit;

  /// No description provided for @previewSettings.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewSettings;

  /// No description provided for @previewHelp.
  ///
  /// In en, this message translates to:
  /// **'You’re looking around without an account. What you try stays on this phone.'**
  String get previewHelp;

  /// No description provided for @previewContinue.
  ///
  /// In en, this message translates to:
  /// **'Keep looking around'**
  String get previewContinue;

  /// No description provided for @needsPartnerBody.
  ///
  /// In en, this message translates to:
  /// **'This part needs the two of you. Invite your person, and your moments and hugs reach each other’s phones.'**
  String get needsPartnerBody;

  /// No description provided for @needsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for the real thing?'**
  String get needsAccountTitle;

  /// No description provided for @needsAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Create an account or sign in, then invite your person. Nothing from the preview is sent.'**
  String get needsAccountBody;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Look around first'**
  String get explore;

  /// No description provided for @keepLookTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your preview look?'**
  String get keepLookTitle;

  /// No description provided for @keepLookBody.
  ///
  /// In en, this message translates to:
  /// **'You chose colors and a room while looking around. Use them for this account too?'**
  String get keepLookBody;

  /// No description provided for @keepLookYes.
  ///
  /// In en, this message translates to:
  /// **'Keep them'**
  String get keepLookYes;

  /// No description provided for @keepLookNo.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get keepLookNo;

  /// No description provided for @statusInMeeting.
  ///
  /// In en, this message translates to:
  /// **'In a meeting'**
  String get statusInMeeting;

  /// No description provided for @statusStudying.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get statusStudying;

  /// No description provided for @statusFocusing.
  ///
  /// In en, this message translates to:
  /// **'Deep focus'**
  String get statusFocusing;

  /// No description provided for @statusOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'On my way'**
  String get statusOnMyWay;

  /// No description provided for @statusTravelling.
  ///
  /// In en, this message translates to:
  /// **'Travelling'**
  String get statusTravelling;

  /// No description provided for @statusTakingBreak.
  ///
  /// In en, this message translates to:
  /// **'Taking a break'**
  String get statusTakingBreak;

  /// No description provided for @statusNeedHug.
  ///
  /// In en, this message translates to:
  /// **'Need a hug'**
  String get statusNeedHug;

  /// No description provided for @statusThinkingOfYou.
  ///
  /// In en, this message translates to:
  /// **'Thinking of you'**
  String get statusThinkingOfYou;

  /// No description provided for @statusLoveYou.
  ///
  /// In en, this message translates to:
  /// **'Love you'**
  String get statusLoveYou;

  /// No description provided for @statusEating.
  ///
  /// In en, this message translates to:
  /// **'Eating'**
  String get statusEating;

  /// No description provided for @statusWorkingOut.
  ///
  /// In en, this message translates to:
  /// **'Working out'**
  String get statusWorkingOut;

  /// No description provided for @statusWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching a show'**
  String get statusWatching;

  /// No description provided for @statusGaming.
  ///
  /// In en, this message translates to:
  /// **'Playing a game'**
  String get statusGaming;

  /// No description provided for @statusUnwell.
  ///
  /// In en, this message translates to:
  /// **'Not feeling well'**
  String get statusUnwell;

  /// No description provided for @agoNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get agoNow;

  /// No description provided for @agoSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count}s ago'**
  String agoSeconds(int count);

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 min ago} other{{count} mins ago}}'**
  String agoMinutes(int count);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 hr ago} other{{count} hrs ago}}'**
  String agoHours(int count);

  /// No description provided for @agoYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get agoYesterday;

  /// No description provided for @agoSecondsSpoken.
  ///
  /// In en, this message translates to:
  /// **'{count} seconds ago'**
  String agoSecondsSpoken(int count);

  /// No description provided for @agoMinutesSpoken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 minute ago} other{{count} minutes ago}}'**
  String agoMinutesSpoken(int count);

  /// No description provided for @agoHoursSpoken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 hour ago} other{{count} hours ago}}'**
  String agoHoursSpoken(int count);

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String timeLeft(String time);

  /// No description provided for @tomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'tomorrow {time}'**
  String tomorrowAt(String time);

  /// No description provided for @momentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Moments'**
  String get momentsTitle;

  /// No description provided for @groupTogether.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get groupTogether;

  /// No description provided for @groupFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get groupFocus;

  /// No description provided for @groupDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get groupDaily;

  /// No description provided for @yourMoment.
  ///
  /// In en, this message translates to:
  /// **'Your moment'**
  String get yourMoment;

  /// No description provided for @shareMoment.
  ///
  /// In en, this message translates to:
  /// **'Share a moment'**
  String get shareMoment;

  /// No description provided for @firstMoment.
  ///
  /// In en, this message translates to:
  /// **'Share your first moment'**
  String get firstMoment;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @shareMissingYou.
  ///
  /// In en, this message translates to:
  /// **'Miss you'**
  String get shareMissingYou;

  /// No description provided for @shareFreeForCall.
  ///
  /// In en, this message translates to:
  /// **'Free to call?'**
  String get shareFreeForCall;

  /// No description provided for @shareSleeping.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get shareSleeping;

  /// No description provided for @shareWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get shareWatching;

  /// No description provided for @shareUnwell.
  ///
  /// In en, this message translates to:
  /// **'Unwell'**
  String get shareUnwell;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'No moments yet'**
  String get nothingYet;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String minutesShort(int count);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String hoursShort(int count);

  /// No description provided for @howLong.
  ///
  /// In en, this message translates to:
  /// **'For how long?'**
  String get howLong;

  /// No description provided for @untilWhen.
  ///
  /// In en, this message translates to:
  /// **'Until when?'**
  String get untilWhen;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @customMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes, from 5 to 1440'**
  String get customMinutes;

  /// No description provided for @visibleTo.
  ///
  /// In en, this message translates to:
  /// **'Until {time} · visible to {name}'**
  String visibleTo(String time, String name);

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @addMinutes.
  ///
  /// In en, this message translates to:
  /// **'+{count} min'**
  String addMinutes(int count);

  /// No description provided for @changeEnd.
  ///
  /// In en, this message translates to:
  /// **'Change end time'**
  String get changeEnd;

  /// No description provided for @endNow.
  ///
  /// In en, this message translates to:
  /// **'End now'**
  String get endNow;

  /// No description provided for @replaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace “{moment}”?'**
  String replaceTitle(String moment);

  /// No description provided for @replaceBody.
  ///
  /// In en, this message translates to:
  /// **'You can share one moment at a time. {name} will see “{next}” instead.'**
  String replaceBody(String name, String next);

  /// No description provided for @replaceYes.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceYes;

  /// No description provided for @endTitle.
  ///
  /// In en, this message translates to:
  /// **'End “{moment}”?'**
  String endTitle(String moment);

  /// No description provided for @endBody.
  ///
  /// In en, this message translates to:
  /// **'{name} won’t see it any more.'**
  String endBody(String name);

  /// No description provided for @endedNote.
  ///
  /// In en, this message translates to:
  /// **'Moment ended'**
  String get endedNote;

  /// No description provided for @gestureHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get gestureHide;

  /// No description provided for @endMovedNote.
  ///
  /// In en, this message translates to:
  /// **'Now until {time}'**
  String endMovedNote(String time);

  /// No description provided for @widgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get widgetsTitle;

  /// No description provided for @widgetsBody.
  ///
  /// In en, this message translates to:
  /// **'{name} on your home screen. The picture changes when your phone refreshes, which can take a while.'**
  String widgetsBody(String name);

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add widget'**
  String get widgetAdd;

  /// No description provided for @widgetCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize widget'**
  String get widgetCustomize;

  /// No description provided for @widgetLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get widgetLater;

  /// No description provided for @widgetSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get widgetSmall;

  /// No description provided for @widgetWide.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get widgetWide;

  /// No description provided for @widgetSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get widgetSize;

  /// No description provided for @widgetColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get widgetColor;

  /// No description provided for @widgetSignature.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get widgetSignature;

  /// No description provided for @widgetMatchApp.
  ///
  /// In en, this message translates to:
  /// **'Match my app'**
  String get widgetMatchApp;

  /// No description provided for @widgetMatchMoment.
  ///
  /// In en, this message translates to:
  /// **'Match moment'**
  String get widgetMatchMoment;

  /// No description provided for @widgetOnHome.
  ///
  /// In en, this message translates to:
  /// **'On your home screen'**
  String get widgetOnHome;

  /// No description provided for @widgetNew.
  ///
  /// In en, this message translates to:
  /// **'New widget'**
  String get widgetNew;

  /// No description provided for @widgetDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get widgetDesign;

  /// No description provided for @widgetNumber.
  ///
  /// In en, this message translates to:
  /// **'{design} · {size}'**
  String widgetNumber(String design, String size);

  /// No description provided for @widgetUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update widget'**
  String get widgetUpdate;

  /// No description provided for @widgetWhich.
  ///
  /// In en, this message translates to:
  /// **'Which widget?'**
  String get widgetWhich;

  /// No description provided for @widgetAll.
  ///
  /// In en, this message translates to:
  /// **'All of them'**
  String get widgetAll;

  /// No description provided for @widgetApplied.
  ///
  /// In en, this message translates to:
  /// **'Saved. Your widget is being redrawn.'**
  String get widgetApplied;

  /// No description provided for @widgetAsked.
  ///
  /// In en, this message translates to:
  /// **'Your phone is asking whether to add it.'**
  String get widgetAsked;

  /// No description provided for @widgetPlaced.
  ///
  /// In en, this message translates to:
  /// **'It’s on your home screen'**
  String get widgetPlaced;

  /// No description provided for @widgetManual.
  ///
  /// In en, this message translates to:
  /// **'1. Touch and hold an empty spot on your home screen.\n2. Tap Widgets and look for Moly.\n3. Drag a widget to where you want it.\nThen choose its design here.'**
  String get widgetManual;

  /// No description provided for @widgetManualIos.
  ///
  /// In en, this message translates to:
  /// **'Your widgets wear the look you choose here. To change just one, touch and hold it and tap Edit Widget.'**
  String get widgetManualIos;

  /// No description provided for @widgetManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Add it yourself'**
  String get widgetManualTitle;

  /// No description provided for @widgetName.
  ///
  /// In en, this message translates to:
  /// **'Show nickname'**
  String get widgetName;

  /// No description provided for @widgetDays.
  ///
  /// In en, this message translates to:
  /// **'Show anniversary'**
  String get widgetDays;

  /// No description provided for @widgetDaysBody.
  ///
  /// In en, this message translates to:
  /// **'On the wide widget'**
  String get widgetDaysBody;

  /// No description provided for @widgetCalm.
  ///
  /// In en, this message translates to:
  /// **'Less decoration'**
  String get widgetCalm;

  /// No description provided for @widgetHideBody.
  ///
  /// In en, this message translates to:
  /// **'Every Moly widget shows a heart instead of your partner. You keep sharing as usual.'**
  String get widgetHideBody;

  /// No description provided for @widgetHint.
  ///
  /// In en, this message translates to:
  /// **'See {name} without opening Moly.'**
  String widgetHint(String name);

  /// No description provided for @designPinkHeart.
  ///
  /// In en, this message translates to:
  /// **'Pink Heart'**
  String get designPinkHeart;

  /// No description provided for @designMoonlight.
  ///
  /// In en, this message translates to:
  /// **'Moonlight'**
  String get designMoonlight;

  /// No description provided for @designBloom.
  ///
  /// In en, this message translates to:
  /// **'Bloom'**
  String get designBloom;

  /// No description provided for @designPostcard.
  ///
  /// In en, this message translates to:
  /// **'Postcard'**
  String get designPostcard;

  /// No description provided for @designSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get designSimple;

  /// No description provided for @designWindowSeat.
  ///
  /// In en, this message translates to:
  /// **'Window Seat'**
  String get designWindowSeat;

  /// No description provided for @designLoveLetter.
  ///
  /// In en, this message translates to:
  /// **'Love Letter'**
  String get designLoveLetter;

  /// No description provided for @designStorybook.
  ///
  /// In en, this message translates to:
  /// **'Storybook'**
  String get designStorybook;

  /// No description provided for @designHeartLocket.
  ///
  /// In en, this message translates to:
  /// **'Heart Locket'**
  String get designHeartLocket;

  /// No description provided for @designNightGarden.
  ///
  /// In en, this message translates to:
  /// **'Night Garden'**
  String get designNightGarden;

  /// No description provided for @personalizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get personalizeTitle;

  /// No description provided for @personalizeBody.
  ///
  /// In en, this message translates to:
  /// **'Only this phone changes. Your partner keeps their own look.'**
  String get personalizeBody;

  /// No description provided for @personalizeHint.
  ///
  /// In en, this message translates to:
  /// **'Colors, rooms and postcards, just for this phone.'**
  String get personalizeHint;

  /// No description provided for @personalizeOpen.
  ///
  /// In en, this message translates to:
  /// **'Personalize'**
  String get personalizeOpen;

  /// No description provided for @previewHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get previewHome;

  /// No description provided for @previewPostcard.
  ///
  /// In en, this message translates to:
  /// **'Postcard'**
  String get previewPostcard;

  /// No description provided for @previewWidget.
  ///
  /// In en, this message translates to:
  /// **'Widget'**
  String get previewWidget;

  /// No description provided for @themes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themes;

  /// No description provided for @themeBlush.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get themeBlush;

  /// No description provided for @themeLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get themeLavender;

  /// No description provided for @themeSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get themeSage;

  /// No description provided for @themeMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get themeMidnight;

  /// No description provided for @themePicnic.
  ///
  /// In en, this message translates to:
  /// **'Peach Picnic'**
  String get themePicnic;

  /// No description provided for @themeCafe.
  ///
  /// In en, this message translates to:
  /// **'Rainy Café'**
  String get themeCafe;

  /// No description provided for @themeRose.
  ///
  /// In en, this message translates to:
  /// **'Rose Garden'**
  String get themeRose;

  /// No description provided for @themeStarglow.
  ///
  /// In en, this message translates to:
  /// **'Starglow'**
  String get themeStarglow;

  /// No description provided for @themeCherry.
  ///
  /// In en, this message translates to:
  /// **'Cherry Blossom'**
  String get themeCherry;

  /// No description provided for @themeOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean Breeze'**
  String get themeOcean;

  /// No description provided for @themeAutumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn Letters'**
  String get themeAutumn;

  /// No description provided for @themeWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter Glow'**
  String get themeWinter;

  /// No description provided for @frames.
  ///
  /// In en, this message translates to:
  /// **'Postcards'**
  String get frames;

  /// No description provided for @framePaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get framePaper;

  /// No description provided for @frameHeart.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get frameHeart;

  /// No description provided for @framePearl.
  ///
  /// In en, this message translates to:
  /// **'Pearl'**
  String get framePearl;

  /// No description provided for @frameRibbon.
  ///
  /// In en, this message translates to:
  /// **'Ribbon'**
  String get frameRibbon;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Light and dark'**
  String get brightness;

  /// No description provided for @brightnessSystem.
  ///
  /// In en, this message translates to:
  /// **'Like my phone'**
  String get brightnessSystem;

  /// No description provided for @brightnessLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get brightnessLight;

  /// No description provided for @brightnessDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get brightnessDark;

  /// No description provided for @rooms.
  ///
  /// In en, this message translates to:
  /// **'Backgrounds'**
  String get rooms;

  /// No description provided for @roomTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme’s room'**
  String get roomTheme;

  /// No description provided for @roomDay.
  ///
  /// In en, this message translates to:
  /// **'Moonlit room in the evening'**
  String get roomDay;

  /// No description provided for @roomDayBody.
  ///
  /// In en, this message translates to:
  /// **'From 7 pm to 6 am, by this phone’s clock.'**
  String get roomDayBody;

  /// No description provided for @accent.
  ///
  /// In en, this message translates to:
  /// **'Own accent color'**
  String get accent;

  /// No description provided for @accentNone.
  ///
  /// In en, this message translates to:
  /// **'Theme’s color'**
  String get accentNone;

  /// No description provided for @accentUnfit.
  ///
  /// In en, this message translates to:
  /// **'This color would be hard to read here. Try a darker or lighter one.'**
  String get accentUnfit;

  /// No description provided for @characters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get characters;

  /// No description provided for @charactersBody.
  ///
  /// In en, this message translates to:
  /// **'Your own little self. Your partner sees it.'**
  String get charactersBody;

  /// No description provided for @shortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get shortcuts;

  /// No description provided for @shortcutsBody.
  ///
  /// In en, this message translates to:
  /// **'These come first on Home. Drag to reorder, swipe left to remove.'**
  String get shortcutsBody;

  /// No description provided for @shortcutAdd.
  ///
  /// In en, this message translates to:
  /// **'Add shortcut'**
  String get shortcutAdd;

  /// No description provided for @shortcutChange.
  ///
  /// In en, this message translates to:
  /// **'Change shortcuts'**
  String get shortcutChange;

  /// No description provided for @shortcutRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get shortcutRemove;

  /// No description provided for @shortcutPick.
  ///
  /// In en, this message translates to:
  /// **'Pick your favorites'**
  String get shortcutPick;

  /// No description provided for @shortcutPickBody.
  ///
  /// In en, this message translates to:
  /// **'{count} of {most} places on Home'**
  String shortcutPickBody(int count, int most);

  /// No description provided for @ownTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get ownTitle;

  /// No description provided for @ownNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get ownNew;

  /// No description provided for @ownPage.
  ///
  /// In en, this message translates to:
  /// **'Your own moment'**
  String get ownPage;

  /// No description provided for @ownPictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get ownPictures;

  /// No description provided for @ownEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get ownEmoji;

  /// No description provided for @ownAnyEmoji.
  ///
  /// In en, this message translates to:
  /// **'Any other emoji'**
  String get ownAnyEmoji;

  /// No description provided for @ownHint.
  ///
  /// In en, this message translates to:
  /// **'Cooking'**
  String get ownHint;

  /// No description provided for @ownMade.
  ///
  /// In en, this message translates to:
  /// **'Pin it to Home or change the order.'**
  String get ownMade;

  /// No description provided for @ownDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It goes from your Home too.'**
  String get ownDeleteBody;

  /// No description provided for @ownEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit moment'**
  String get ownEdit;

  /// No description provided for @usualLength.
  ///
  /// In en, this message translates to:
  /// **'Usual length'**
  String get usualLength;

  /// No description provided for @favoriteReply.
  ///
  /// In en, this message translates to:
  /// **'Favorite reply'**
  String get favoriteReply;

  /// No description provided for @favoriteReplyNone.
  ///
  /// In en, this message translates to:
  /// **'Whatever fits'**
  String get favoriteReplyNone;

  /// No description provided for @presets.
  ///
  /// In en, this message translates to:
  /// **'My looks'**
  String get presets;

  /// No description provided for @presetsBody.
  ///
  /// In en, this message translates to:
  /// **'{count} of {limit} saved'**
  String presetsBody(int count, int limit);

  /// No description provided for @presetSave.
  ///
  /// In en, this message translates to:
  /// **'Save this look'**
  String get presetSave;

  /// No description provided for @presetName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get presetName;

  /// No description provided for @presetRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get presetRename;

  /// No description provided for @presetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get presetDelete;

  /// No description provided for @presetOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String presetOptions(String name);

  /// No description provided for @presetLimit.
  ///
  /// In en, this message translates to:
  /// **'You have {limit} saved. A bigger plan has room for more.'**
  String presetLimit(int limit);

  /// No description provided for @presetReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Kept from your earlier plan. You can use or delete it.'**
  String get presetReadOnly;

  /// No description provided for @presetDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Only this saved look goes. Moly stays as it looks now.'**
  String get presetDeleteBody;

  /// No description provided for @presetDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String presetDeleteTitle(String name);

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get schedule;

  /// No description provided for @scheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Change to a saved look at a time of day. Up to {count}.'**
  String scheduleBody(int count);

  /// No description provided for @scheduleActive.
  ///
  /// In en, this message translates to:
  /// **'Your timetable is choosing the look right now. What you apply here shows once the timetable is empty.'**
  String get scheduleActive;

  /// No description provided for @scheduleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get scheduleAdd;

  /// No description provided for @scheduleNeedsPreset.
  ///
  /// In en, this message translates to:
  /// **'Save a look first'**
  String get scheduleNeedsPreset;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get applied;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset how Moly looks?'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Colors, room, postcard and shortcuts go back to the start. Your saved looks stay.'**
  String get resetBody;

  /// No description provided for @includedIn.
  ///
  /// In en, this message translates to:
  /// **'Included in {plan}'**
  String includedIn(String plan);

  /// No description provided for @lockedApply.
  ///
  /// In en, this message translates to:
  /// **'This look uses something from {plan}. You can go on looking at it here.'**
  String lockedApply(String plan);

  /// No description provided for @seePlans.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get seePlans;

  /// No description provided for @plans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plans;

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what fits you two'**
  String get plansTitle;

  /// No description provided for @plansBody.
  ///
  /// In en, this message translates to:
  /// **'Everything that connects you is free, for both of you. Plans only add more ways to decorate.'**
  String get plansBody;

  /// No description provided for @planNameFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planNameFree;

  /// No description provided for @planNamePlus.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get planNamePlus;

  /// No description provided for @planNamePro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get planNamePro;

  /// No description provided for @planNameLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planNameLifetime;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay'**
  String get planFree;

  /// No description provided for @planFreeBody.
  ///
  /// In en, this message translates to:
  /// **'All moments, timers, replies, pairing and privacy. Both picture widgets.'**
  String get planFreeBody;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planInstead.
  ///
  /// In en, this message translates to:
  /// **'{price}, instead of {before} for twelve single months'**
  String planInstead(String price, String before);

  /// No description provided for @planSave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String planSave(int percent);

  /// No description provided for @planOnce.
  ///
  /// In en, this message translates to:
  /// **'Pay once, keep it'**
  String get planOnce;

  /// No description provided for @planOncePrice.
  ///
  /// In en, this message translates to:
  /// **'{price} once'**
  String planOncePrice(String price);

  /// No description provided for @planPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String planPerMonth(String price);

  /// No description provided for @planPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price} a year'**
  String planPerYear(String price);

  /// No description provided for @planLine.
  ///
  /// In en, this message translates to:
  /// **'{widgets} widget designs, {themes} themes, {rooms} rooms'**
  String planLine(int widgets, int themes, int rooms);

  /// No description provided for @planLineMore.
  ///
  /// In en, this message translates to:
  /// **'{frames} postcards, {outfits, plural, =0{} other{{outfits} matching outfits, }}{presets, plural, one{1 saved look} other{{presets} saved looks}}'**
  String planLineMore(int frames, int outfits, int presets);

  /// No description provided for @planCustom.
  ///
  /// In en, this message translates to:
  /// **'Own accent color and a timetable for your looks'**
  String get planCustom;

  /// No description provided for @planLifetime.
  ///
  /// In en, this message translates to:
  /// **'Everything in Pro, for good'**
  String get planLifetime;

  /// No description provided for @planCovers.
  ///
  /// In en, this message translates to:
  /// **'Covers both of you'**
  String get planCovers;

  /// No description provided for @planAll.
  ///
  /// In en, this message translates to:
  /// **'Everything in {plan}'**
  String planAll(String plan);

  /// No description provided for @planMoreThemes.
  ///
  /// In en, this message translates to:
  /// **'{count} more themes, each with its own room'**
  String planMoreThemes(int count);

  /// No description provided for @planMoreThings.
  ///
  /// In en, this message translates to:
  /// **'{frames} more postcards and {outfits} patterned outfits'**
  String planMoreThings(int frames, int outfits);

  /// No description provided for @planMoreWidgets.
  ///
  /// In en, this message translates to:
  /// **'{count} more widget designs'**
  String planMoreWidgets(int count);

  /// No description provided for @planMorePresets.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} saved looks'**
  String planMorePresets(int count);

  /// No description provided for @planNoSubscription.
  ///
  /// In en, this message translates to:
  /// **'One payment, no subscription'**
  String get planNoSubscription;

  /// No description provided for @planWidgets.
  ///
  /// In en, this message translates to:
  /// **'Widget designs'**
  String get planWidgets;

  /// No description provided for @planCompare.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get planCompare;

  /// No description provided for @planCompareNote.
  ///
  /// In en, this message translates to:
  /// **'Lifetime has everything that Pro has.'**
  String get planCompareNote;

  /// No description provided for @planRowMonth.
  ///
  /// In en, this message translates to:
  /// **'Price a month'**
  String get planRowMonth;

  /// No description provided for @planRowYear.
  ///
  /// In en, this message translates to:
  /// **'Price a year'**
  String get planRowYear;

  /// No description provided for @planRowMoments.
  ///
  /// In en, this message translates to:
  /// **'Moments, replies and pairing'**
  String get planRowMoments;

  /// No description provided for @planRowWidgets.
  ///
  /// In en, this message translates to:
  /// **'Widget designs'**
  String get planRowWidgets;

  /// No description provided for @planRowThemes.
  ///
  /// In en, this message translates to:
  /// **'Themes and rooms'**
  String get planRowThemes;

  /// No description provided for @planRowFrames.
  ///
  /// In en, this message translates to:
  /// **'Postcards'**
  String get planRowFrames;

  /// No description provided for @planRowPresets.
  ///
  /// In en, this message translates to:
  /// **'Saved looks'**
  String get planRowPresets;

  /// No description provided for @planHas.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get planHas;

  /// No description provided for @planHasNot.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get planHasNot;

  /// No description provided for @planOffShort.
  ///
  /// In en, this message translates to:
  /// **'Not on sale yet. Prices may change.'**
  String get planOffShort;

  /// No description provided for @planOpenPersonalize.
  ///
  /// In en, this message translates to:
  /// **'Try it in Personalize'**
  String get planOpenPersonalize;

  /// No description provided for @planCurrent.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get planCurrent;

  /// No description provided for @planThroughPartner.
  ///
  /// In en, this message translates to:
  /// **'Included through your partner'**
  String get planThroughPartner;

  /// No description provided for @planPending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is waiting for the store.'**
  String get planPending;

  /// No description provided for @planGrace.
  ///
  /// In en, this message translates to:
  /// **'Your store couldn’t renew. Your plan keeps working while it tries again.'**
  String get planGrace;

  /// No description provided for @planCanceled.
  ///
  /// In en, this message translates to:
  /// **'Won’t renew. Yours until {date}.'**
  String planCanceled(String date);

  /// No description provided for @planUntil.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}.'**
  String planUntil(String date);

  /// No description provided for @planEnded.
  ///
  /// In en, this message translates to:
  /// **'Your plan has ended. Your choices are kept and come back if you renew.'**
  String get planEnded;

  /// No description provided for @planBuy.
  ///
  /// In en, this message translates to:
  /// **'Get {plan}'**
  String planBuy(String plan);

  /// No description provided for @planKeepFree.
  ///
  /// In en, this message translates to:
  /// **'Keep using Free'**
  String get planKeepFree;

  /// No description provided for @planOff.
  ///
  /// In en, this message translates to:
  /// **'Not on sale yet. You can already try every look in Personalize.'**
  String get planOff;

  /// No description provided for @planTest.
  ///
  /// In en, this message translates to:
  /// **'Test shop. No real money.'**
  String get planTest;

  /// No description provided for @planYours.
  ///
  /// In en, this message translates to:
  /// **'{plan} is yours, for both of you'**
  String planYours(String plan);

  /// No description provided for @planStoreClosed.
  ///
  /// In en, this message translates to:
  /// **'The store couldn’t finish this. Please try again later.'**
  String get planStoreClosed;

  /// No description provided for @planOtherStore.
  ///
  /// In en, this message translates to:
  /// **'You already pay for a plan on another kind of phone. Please end it there too, or you pay twice.'**
  String get planOtherStore;

  /// No description provided for @planManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get planManage;

  /// No description provided for @deleteSubscription.
  ///
  /// In en, this message translates to:
  /// **'Your subscription doesn’t end with your account. Please end it in your store too.'**
  String get deleteSubscription;

  /// No description provided for @planRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get planRestore;

  /// No description provided for @planRestored.
  ///
  /// In en, this message translates to:
  /// **'Your purchases are up to date'**
  String get planRestored;

  /// No description provided for @planNothing.
  ///
  /// In en, this message translates to:
  /// **'No purchase found for this account'**
  String get planNothing;

  /// No description provided for @planTerms.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew until you cancel them in your store, at least a day before the next payment. Your purchase belongs to you. Your partner is included while you are paired.'**
  String get planTerms;

  /// No description provided for @planLifetimeNote.
  ///
  /// In en, this message translates to:
  /// **'Already subscribed? Buying Lifetime doesn’t cancel a subscription. Please end it in your store.'**
  String get planLifetimeNote;

  /// No description provided for @planLifetimeRunning.
  ///
  /// In en, this message translates to:
  /// **'You have a running subscription. Lifetime doesn’t cancel it, so please end it in your store too.'**
  String get planLifetimeRunning;

  /// No description provided for @planNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in first, so your plan belongs to you'**
  String get planNeedsAccount;

  /// No description provided for @planTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test purchase'**
  String get planTestTitle;

  /// No description provided for @planTestBody.
  ///
  /// In en, this message translates to:
  /// **'This is a test server. {plan} is switched on without paying.'**
  String planTestBody(String plan);

  /// No description provided for @planPrivacy.
  ///
  /// In en, this message translates to:
  /// **'We keep a reference to your purchase and its end date, no payment details.'**
  String get planPrivacy;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Look and widgets'**
  String get settingsAppearance;

  /// No description provided for @settingsAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Text size, contrast and reduced motion follow your phone’s settings. Moly’s colors keep enough contrast in every theme.'**
  String get settingsAccessibility;

  /// No description provided for @settingsLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get settingsLicences;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTerms;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacy;

  /// No description provided for @legalVersion.
  ///
  /// In en, this message translates to:
  /// **'Version of {date}'**
  String legalVersion(String date);

  /// No description provided for @legalKeep.
  ///
  /// In en, this message translates to:
  /// **'Save or share a copy'**
  String get legalKeep;

  /// No description provided for @legalDraft.
  ///
  /// In en, this message translates to:
  /// **'This is a draft. The details in double brackets are still missing.'**
  String get legalDraft;

  /// No description provided for @agreeTerms.
  ///
  /// In en, this message translates to:
  /// **'I’m at least {age} years old and agree to the {terms}.'**
  String agreeTerms(int age, String terms);

  /// No description provided for @agreeMissing.
  ///
  /// In en, this message translates to:
  /// **'Please tick the box to go on'**
  String get agreeMissing;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @legalEnglish.
  ///
  /// In en, this message translates to:
  /// **'This text is only in English.'**
  String get legalEnglish;

  /// No description provided for @guide.
  ///
  /// In en, this message translates to:
  /// **'How Moly works'**
  String get guide;

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get guideSkip;

  /// No description provided for @guideNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideNext;

  /// No description provided for @guideHow.
  ///
  /// In en, this message translates to:
  /// **'Show me how'**
  String get guideHow;

  /// No description provided for @guideOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Widgets'**
  String get guideOpen;

  /// No description provided for @guideShareBody.
  ///
  /// In en, this message translates to:
  /// **'One tap shows your partner how you are.'**
  String get guideShareBody;

  /// No description provided for @guideLove.
  ///
  /// In en, this message translates to:
  /// **'Send some love'**
  String get guideLove;

  /// No description provided for @guideLoveBody.
  ///
  /// In en, this message translates to:
  /// **'A hug, a kiss or just a hi.'**
  String get guideLoveBody;

  /// No description provided for @guideHold.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold'**
  String get guideHold;

  /// No description provided for @guideHoldBody.
  ///
  /// In en, this message translates to:
  /// **'An empty spot on your Home Screen.'**
  String get guideHoldBody;

  /// No description provided for @guideEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap the brush'**
  String get guideEdit;

  /// No description provided for @guideEditBody.
  ///
  /// In en, this message translates to:
  /// **'On some iPhones it says Edit.'**
  String get guideEditBody;

  /// No description provided for @guideMenu.
  ///
  /// In en, this message translates to:
  /// **'Tap Add Widget'**
  String get guideMenu;

  /// No description provided for @guideMenuBody.
  ///
  /// In en, this message translates to:
  /// **'It’s the first one.'**
  String get guideMenuBody;

  /// No description provided for @guideFind.
  ///
  /// In en, this message translates to:
  /// **'Look for Moly'**
  String get guideFind;

  /// No description provided for @guideFindBody.
  ///
  /// In en, this message translates to:
  /// **'Type its name, then tap it.'**
  String get guideFindBody;

  /// No description provided for @guideSize.
  ///
  /// In en, this message translates to:
  /// **'Pick a size'**
  String get guideSize;

  /// No description provided for @guideSizeBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe, then tap Add Widget.'**
  String get guideSizeBody;

  /// No description provided for @guideAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap Add widget'**
  String get guideAdd;

  /// No description provided for @guideAddBody.
  ///
  /// In en, this message translates to:
  /// **'In Moly, under Widgets.'**
  String get guideAddBody;

  /// No description provided for @guideAsk.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get guideAsk;

  /// No description provided for @guideAskBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone asks once. That’s all.'**
  String get guideAskBody;

  /// No description provided for @errorPlan.
  ///
  /// In en, this message translates to:
  /// **'That isn’t in your plan.'**
  String get errorPlan;

  /// No description provided for @togetherFor.
  ///
  /// In en, this message translates to:
  /// **'Together for'**
  String get togetherFor;

  /// No description provided for @togetherSinceToday.
  ///
  /// In en, this message translates to:
  /// **'Together since today'**
  String get togetherSinceToday;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get today;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 year} other{{count} years}}'**
  String years(int count);

  /// No description provided for @daysShort.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String daysShort(int days);

  /// No description provided for @yearsShort.
  ///
  /// In en, this message translates to:
  /// **'{years}y'**
  String yearsShort(int years);

  /// No description provided for @yearsDaysShort.
  ///
  /// In en, this message translates to:
  /// **'{years}y {days}d'**
  String yearsDaysShort(int years, int days);

  /// No description provided for @anniversaryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add anniversary'**
  String get anniversaryAdd;

  /// No description provided for @anniversaryChange.
  ///
  /// In en, this message translates to:
  /// **'Change the day'**
  String get anniversaryChange;

  /// No description provided for @anniversaryToday.
  ///
  /// In en, this message translates to:
  /// **'Happy anniversary'**
  String get anniversaryToday;

  /// No description provided for @anniversaryTitle.
  ///
  /// In en, this message translates to:
  /// **'When did you meet?'**
  String get anniversaryTitle;

  /// No description provided for @anniversarySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved for you and {name}'**
  String anniversarySaved(String name);

  /// No description provided for @anniversaryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your anniversary is removed'**
  String get anniversaryRemoved;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @tabShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get tabShop;

  /// No description provided for @heartsNumber.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 Heart} other{{count} Hearts}}'**
  String heartsNumber(int count);

  /// No description provided for @heartsBalanceSpoken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 Heart} other{{count} Hearts}}. Get more'**
  String heartsBalanceSpoken(int count);

  /// No description provided for @heartsYours.
  ///
  /// In en, this message translates to:
  /// **'Your balance'**
  String get heartsYours;

  /// No description provided for @heartsGet.
  ///
  /// In en, this message translates to:
  /// **'Get Hearts'**
  String get heartsGet;

  /// No description provided for @heartsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get heartsHistory;

  /// No description provided for @heartsSample.
  ///
  /// In en, this message translates to:
  /// **'Sample only. No real ads or payments.'**
  String get heartsSample;

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily streak'**
  String get streakTitle;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak'**
  String streakDays(int days);

  /// No description provided for @streakInARow.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Day one!} other{{days} days in a row!}}'**
  String streakInARow(int days);

  /// No description provided for @streakBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get streakBack;

  /// No description provided for @streakToday.
  ///
  /// In en, this message translates to:
  /// **'+{count} Hearts today'**
  String streakToday(int count);

  /// No description provided for @streakEarned.
  ///
  /// In en, this message translates to:
  /// **'You earned {count} Hearts today.'**
  String streakEarned(int count);

  /// No description provided for @streakBest.
  ///
  /// In en, this message translates to:
  /// **'Your best: {days} days'**
  String streakBest(int days);

  /// No description provided for @streakWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get streakWeek;

  /// No description provided for @streakDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of 7'**
  String streakDay(int day);

  /// No description provided for @streakBonus.
  ///
  /// In en, this message translates to:
  /// **'{count} bonus Hearts on day 7'**
  String streakBonus(int count);

  /// No description provided for @streakBonusDone.
  ///
  /// In en, this message translates to:
  /// **'{count} bonus Hearts are yours'**
  String streakBonusDone(int count);

  /// No description provided for @streakNow.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get streakNow;

  /// No description provided for @heartsPlus.
  ///
  /// In en, this message translates to:
  /// **'+{count} Hearts'**
  String heartsPlus(int count);

  /// No description provided for @streakShow.
  ///
  /// In en, this message translates to:
  /// **'My streak on Home'**
  String get streakShow;

  /// No description provided for @streakMore.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{One more day to {count} extra Hearts} other{{days} more days to {count} extra Hearts}}'**
  String streakMore(int days, int count);

  /// No description provided for @streakWhole.
  ///
  /// In en, this message translates to:
  /// **'A whole week! {count} extra Hearts for you'**
  String streakWhole(int count);

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collect;

  /// No description provided for @collectHearts.
  ///
  /// In en, this message translates to:
  /// **'Collect {count} Hearts'**
  String collectHearts(int count);

  /// No description provided for @collectReady.
  ///
  /// In en, this message translates to:
  /// **'{count} to collect'**
  String collectReady(int count);

  /// No description provided for @sounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get sounds;

  /// No description provided for @heartsExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get heartsExplore;

  /// No description provided for @shopAbout.
  ///
  /// In en, this message translates to:
  /// **'Avatars and extras'**
  String get shopAbout;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @achievementsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} unlocked'**
  String achievementsDone(int done, int all);

  /// No description provided for @achievementsBody.
  ///
  /// In en, this message translates to:
  /// **'Small moments worth celebrating.'**
  String get achievementsBody;

  /// No description provided for @achievedOn.
  ///
  /// In en, this message translates to:
  /// **'Earned on {date}'**
  String achievedOn(String date);

  /// No description provided for @achieveHello.
  ///
  /// In en, this message translates to:
  /// **'First hello'**
  String get achieveHello;

  /// No description provided for @achieveHelloBody.
  ///
  /// In en, this message translates to:
  /// **'Share your first moment.'**
  String get achieveHelloBody;

  /// No description provided for @achieveHugs.
  ///
  /// In en, this message translates to:
  /// **'Warm wishes'**
  String get achieveHugs;

  /// No description provided for @achieveHugsBody.
  ///
  /// In en, this message translates to:
  /// **'Send a hug on {count} days.'**
  String achieveHugsBody(int count);

  /// No description provided for @achieveWeek.
  ///
  /// In en, this message translates to:
  /// **'One sweet week'**
  String get achieveWeek;

  /// No description provided for @achieveWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Come by {count} days in a row.'**
  String achieveWeekBody(int count);

  /// No description provided for @achieveNights.
  ///
  /// In en, this message translates to:
  /// **'Night owl'**
  String get achieveNights;

  /// No description provided for @achieveNightsBody.
  ///
  /// In en, this message translates to:
  /// **'Say good night on {count} days.'**
  String achieveNightsBody(int count);

  /// No description provided for @achieveClose.
  ///
  /// In en, this message translates to:
  /// **'Close at heart'**
  String get achieveClose;

  /// No description provided for @achieveCloseBody.
  ///
  /// In en, this message translates to:
  /// **'Share {count} moments.'**
  String achieveCloseBody(int count);

  /// No description provided for @achieveCloseNote.
  ///
  /// In en, this message translates to:
  /// **'Each kind counts once a day.'**
  String get achieveCloseNote;

  /// No description provided for @shopAvatars.
  ///
  /// In en, this message translates to:
  /// **'Avatars'**
  String get shopAvatars;

  /// No description provided for @shopExtras.
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get shopExtras;

  /// No description provided for @shopHearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get shopHearts;

  /// No description provided for @shopPickLook.
  ///
  /// In en, this message translates to:
  /// **'Pick a new look'**
  String get shopPickLook;

  /// No description provided for @shopFinishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing touches'**
  String get shopFinishing;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'My collection'**
  String get collection;

  /// No description provided for @collectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'What you unlock waits here.'**
  String get collectionEmpty;

  /// No description provided for @toShop.
  ///
  /// In en, this message translates to:
  /// **'To the shop'**
  String get toShop;

  /// No description provided for @itemAvatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get itemAvatar;

  /// No description provided for @itemExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get itemExtra;

  /// No description provided for @itemBunny.
  ///
  /// In en, this message translates to:
  /// **'Berry Bunny'**
  String get itemBunny;

  /// No description provided for @itemMoon.
  ///
  /// In en, this message translates to:
  /// **'Moonbeam'**
  String get itemMoon;

  /// No description provided for @itemCocoa.
  ///
  /// In en, this message translates to:
  /// **'Cocoa Bear'**
  String get itemCocoa;

  /// No description provided for @itemTulip.
  ///
  /// In en, this message translates to:
  /// **'Tulip Days'**
  String get itemTulip;

  /// No description provided for @itemBow.
  ///
  /// In en, this message translates to:
  /// **'Sweetheart'**
  String get itemBow;

  /// No description provided for @itemEarmuffs.
  ///
  /// In en, this message translates to:
  /// **'Starry Fluff'**
  String get itemEarmuffs;

  /// No description provided for @itemOwned.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get itemOwned;

  /// No description provided for @itemWorn.
  ///
  /// In en, this message translates to:
  /// **'Wearing'**
  String get itemWorn;

  /// No description provided for @itemWear.
  ///
  /// In en, this message translates to:
  /// **'Wear it'**
  String get itemWear;

  /// No description provided for @itemTakeOff.
  ///
  /// In en, this message translates to:
  /// **'Take it off'**
  String get itemTakeOff;

  /// No description provided for @itemHood.
  ///
  /// In en, this message translates to:
  /// **'Doesn’t go with {name}'**
  String itemHood(String name);

  /// No description provided for @unlockAfter.
  ///
  /// In en, this message translates to:
  /// **'After unlocking'**
  String get unlockAfter;

  /// No description provided for @unlockMissing.
  ///
  /// In en, this message translates to:
  /// **'Still needed'**
  String get unlockMissing;

  /// No description provided for @unlockFor.
  ///
  /// In en, this message translates to:
  /// **'Unlock for {count} Hearts'**
  String unlockFor(int count);

  /// No description provided for @unlockLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get unlockLater;

  /// No description provided for @unlockFree.
  ///
  /// In en, this message translates to:
  /// **'Free ways to earn'**
  String get unlockFree;

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked!'**
  String get unlocked;

  /// No description provided for @unlockedLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 Heart left} other{{count} Hearts left}}'**
  String unlockedLeft(int count);

  /// No description provided for @unlockedLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get unlockedLater;

  /// No description provided for @wornSample.
  ///
  /// In en, this message translates to:
  /// **'Sample only: you look the same on Home'**
  String get wornSample;

  /// No description provided for @heartsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Hearts belong to an account. Sign in first.'**
  String get heartsSignIn;

  /// No description provided for @adTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad'**
  String get adTitle;

  /// No description provided for @adRule.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min · Up to {count} a day'**
  String adRule(int minutes, int count);

  /// No description provided for @adWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch ad for {count} Hearts'**
  String adWatch(int count);

  /// No description provided for @adIn.
  ///
  /// In en, this message translates to:
  /// **'Available in {minutes} min'**
  String adIn(int minutes);

  /// No description provided for @adFull.
  ///
  /// In en, this message translates to:
  /// **'See you tomorrow'**
  String get adFull;

  /// No description provided for @adNone.
  ///
  /// In en, this message translates to:
  /// **'No ad right now'**
  String get adNone;

  /// No description provided for @adChecking.
  ///
  /// In en, this message translates to:
  /// **'On its way…'**
  String get adChecking;

  /// No description provided for @adChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad choices'**
  String get adChoices;

  /// No description provided for @adLate.
  ///
  /// In en, this message translates to:
  /// **'Your Hearts are on their way'**
  String get adLate;

  /// No description provided for @adSkipped.
  ///
  /// In en, this message translates to:
  /// **'Closed early. No Hearts this time'**
  String get adSkipped;

  /// No description provided for @adSample.
  ///
  /// In en, this message translates to:
  /// **'A pretend ad'**
  String get adSample;

  /// No description provided for @adClose.
  ///
  /// In en, this message translates to:
  /// **'Close ad'**
  String get adClose;

  /// No description provided for @shopSoon.
  ///
  /// In en, this message translates to:
  /// **'Opens soon'**
  String get shopSoon;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your first Hearts will stand here.'**
  String get historyEmpty;

  /// No description provided for @historyEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get historyEarlier;

  /// No description provided for @heartsBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy Hearts'**
  String get heartsBuy;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get soon;

  /// No description provided for @packsSoon.
  ///
  /// In en, this message translates to:
  /// **'Heart packs open soon'**
  String get packsSoon;

  /// No description provided for @adSoon.
  ///
  /// In en, this message translates to:
  /// **'Ads for Hearts open soon'**
  String get adSoon;

  /// No description provided for @packsOnce.
  ///
  /// In en, this message translates to:
  /// **'One-time purchases. Hearts never expire.'**
  String get packsOnce;

  /// No description provided for @packSure.
  ///
  /// In en, this message translates to:
  /// **'A pretend purchase. {price} is a sample price, and nobody pays.'**
  String packSure(String price);

  /// No description provided for @packBuy.
  ///
  /// In en, this message translates to:
  /// **'Pretend to buy'**
  String get packBuy;

  /// No description provided for @packWaits.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the payment'**
  String get packWaits;

  /// No description provided for @errorPrice.
  ///
  /// In en, this message translates to:
  /// **'The price has just changed. Have another look.'**
  String get errorPrice;

  /// No description provided for @errorHearts.
  ///
  /// In en, this message translates to:
  /// **'You don’t have enough Hearts for that.'**
  String get errorHearts;

  /// No description provided for @offlineShort.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get offlineShort;

  /// No description provided for @reasonVisit.
  ///
  /// In en, this message translates to:
  /// **'Daily visit'**
  String get reasonVisit;

  /// No description provided for @reasonWeek.
  ///
  /// In en, this message translates to:
  /// **'A whole week'**
  String get reasonWeek;

  /// No description provided for @reasonPack.
  ///
  /// In en, this message translates to:
  /// **'Heart pack'**
  String get reasonPack;

  /// No description provided for @reasonRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get reasonRefund;

  /// No description provided for @reasonSample.
  ///
  /// In en, this message translates to:
  /// **'Sample Hearts'**
  String get reasonSample;

  /// No description provided for @refundBelow.
  ///
  /// In en, this message translates to:
  /// **'A refund took back Hearts you had already spent.'**
  String get refundBelow;

  /// No description provided for @deleteHearts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Your 1 Heart and everything you unlocked go with it.} other{Your {count} Hearts and everything you unlocked go with it.}}'**
  String deleteHearts(int count);

  /// No description provided for @sampleTry.
  ///
  /// In en, this message translates to:
  /// **'Try states'**
  String get sampleTry;

  /// No description provided for @sampleNextDay.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow'**
  String get sampleNextDay;

  /// No description provided for @sampleMissDay.
  ///
  /// In en, this message translates to:
  /// **'Miss a day'**
  String get sampleMissDay;

  /// No description provided for @sampleSkipPause.
  ///
  /// In en, this message translates to:
  /// **'Skip the 30 minutes'**
  String get sampleSkipPause;

  /// No description provided for @sampleNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ad available: on or off'**
  String get sampleNoAds;

  /// No description provided for @sampleSlow.
  ///
  /// In en, this message translates to:
  /// **'Payment has to wait: on or off'**
  String get sampleSlow;

  /// No description provided for @sampleSettle.
  ///
  /// In en, this message translates to:
  /// **'The payment arrives'**
  String get sampleSettle;

  /// No description provided for @sampleRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund the last pack'**
  String get sampleRefund;

  /// No description provided for @sampleSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend almost everything'**
  String get sampleSpend;

  /// No description provided for @sampleReset.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get sampleReset;

  /// No description provided for @errorLimit.
  ///
  /// In en, this message translates to:
  /// **'A moment can last 24 hours at most.'**
  String get errorLimit;

  /// No description provided for @errorEnd.
  ///
  /// In en, this message translates to:
  /// **'That time has already passed.'**
  String get errorEnd;

  /// No description provided for @errorBillingOff.
  ///
  /// In en, this message translates to:
  /// **'Buying isn’t switched on yet.'**
  String get errorBillingOff;

  /// No description provided for @errorPurchase.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t confirm that purchase. Nothing has changed.'**
  String get errorPurchase;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'Your partner’s character and the moment they shared. Updates when your phone refreshes.'**
  String get widgetDescription;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'Open Moly'**
  String get widgetOpen;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'Hug sent'**
  String get hugSent;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'Hi sent'**
  String get hiSent;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'Shared {time}'**
  String sharedAt(String time);

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'{days}d together'**
  String togetherDays(int days);

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'{years}y together'**
  String togetherYears(int years);

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'{years}y {days}d together'**
  String togetherYearsDays(int years, int days);

  /// Android writes the age, like 12m. What stands behind it, with its space. Empty where the word would stand before it.
  ///
  /// In en, this message translates to:
  /// **' ago'**
  String get agoAfter;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'As chosen in Moly'**
  String get widgetAsChosen;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get widgetLook;

  /// For the widgets only, see tool/widget_words.dart
  ///
  /// In en, this message translates to:
  /// **'Choose a design and colors for this widget.'**
  String get widgetLookBody;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return StringsAr();
    case 'de':
      return StringsDe();
    case 'en':
      return StringsEn();
    case 'es':
      return StringsEs();
    case 'fr':
      return StringsFr();
    case 'hi':
      return StringsHi();
    case 'id':
      return StringsId();
    case 'it':
      return StringsIt();
    case 'ja':
      return StringsJa();
    case 'ko':
      return StringsKo();
    case 'pt':
      return StringsPt();
    case 'ru':
      return StringsRu();
    case 'tr':
      return StringsTr();
    case 'zh':
      return StringsZh();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
