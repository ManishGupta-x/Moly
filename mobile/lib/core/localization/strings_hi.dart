// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class StringsHi extends Strings {
  StringsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'प्यार के छोटे-छोटे पल।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get back => 'वापस';

  @override
  String get done => 'हो गया';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get signUpTitle => 'Moly से जुड़ें';

  @override
  String get signInTitle => 'फिर से स्वागत है';

  @override
  String get emailLabel => 'ईमेल पता';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'हम आपको 6 अंकों का कोड ईमेल करेंगे।';

  @override
  String get emailHelpMore => 'पासवर्ड की ज़रूरत नहीं।';

  @override
  String get clear => 'मिटाएँ';

  @override
  String get emailInvalid => 'यह ईमेल पता सही नहीं लगता।';

  @override
  String get sendCode => 'कोड भेजें';

  @override
  String get codeTitle => 'अपना ईमेल देखें';

  @override
  String get codeHelp => 'यहाँ भेजा गया 6 अंकों का कोड डालें';

  @override
  String get codeMissing => 'कोड नहीं मिला?';

  @override
  String get codeResend => 'कोड फिर भेजें';

  @override
  String get codeChangeEmail => 'ईमेल पता बदलें';

  @override
  String get nameTitle => 'आपका नाम क्या है?';

  @override
  String get nameHelp => 'वह नाम चुनें जो पार्टनर को\nMoly पर दिखेगा।';

  @override
  String get nameLabel => 'पहला नाम या प्यार का नाम';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'इसे बाद में बदला जा सकता है।';

  @override
  String get nameSubmit => 'अकाउंट बनाएँ';

  @override
  String stepOf(int step, int count) {
    return '$count में से $step';
  }

  @override
  String get codeLabel => 'वेरिफ़िकेशन कोड';

  @override
  String get codeSubmit => 'ईमेल वेरिफ़ाई करें';

  @override
  String get codeAgain => 'नया कोड भेजें';

  @override
  String get codeResent => 'नया कोड आ रहा है';

  @override
  String get characterTitle => 'आपका छोटा रूप';

  @override
  String get characterHint => 'पार्टनर के फ़ोन पर आपका रूप ऐसा होगा।';

  @override
  String get nicknameLabel => 'प्यार का नाम';

  @override
  String get nicknameMissing => 'पार्टनर के लिए आपका नाम क्या है?';

  @override
  String get optionBase => 'कैरेक्टर';

  @override
  String get optionSkin => 'त्वचा';

  @override
  String get optionHairColor => 'बाल';

  @override
  String get optionOutfitColor => 'कपड़े';

  @override
  String get outfitSets => 'पैटर्न वाले कपड़े';

  @override
  String get outfitSetsBody => 'ये थीम से मेल खाते हैं। पार्टनर को आपके कपड़े दिखते हैं।';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $count में से $number';
  }

  @override
  String get characterSave => 'यही हूँ मैं';

  @override
  String get pairTitle => 'एक-दूसरे को ढूँढें';

  @override
  String get pairBody => 'Moly सिर्फ़ आप दोनों के लिए है। जुड़ने के लिए दोनों की हाँ चाहिए।';

  @override
  String get pairCreate => 'न्योता बनाएँ';

  @override
  String get pairHaveCode => 'मेरे पास कोड है';

  @override
  String get pairCodeLabel => 'न्योते का कोड';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'जुड़ें';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'इस फ़ोन पर पिछली जोड़ी ख़त्म हो गई है। ऑनलाइन आने तक Moly खुला रखें, ताकि यह दोनों के लिए ख़त्म हो जाए।';

  @override
  String get needsPartnerTitle => 'पहले पार्टनर चाहिए';

  @override
  String get inviteTitle => 'अपने ख़ास को बुलाएँ';

  @override
  String get inviteBody => 'यह कोड भेजें। यह एक बार और 15 मिनट तक काम करता है।';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'न्योते का कोड $code';
  }

  @override
  String get inviteShare => 'कोड भेजें';

  @override
  String inviteShareText(String code) {
    return 'मैंने तुम्हारी होम स्क्रीन के लिए अपना एक छोटा रूप बनाया है। Moly पर साथ जुड़ें? मेरा कोड है $code';
  }

  @override
  String get inviteWaiting => 'कोड डाले जाने का इंतज़ार है…';

  @override
  String get inviteCancel => 'न्योता रद्द करें';

  @override
  String get inviteClosedTitle => 'यह न्योता बंद हो गया';

  @override
  String get inviteClosedBody => 'यह इस्तेमाल हो गया, रद्द हुआ या इसका समय निकल गया। कुछ भी साझा नहीं हुआ।';

  @override
  String get inviteFresh => 'फिर से शुरू करें';

  @override
  String confirmTitle(String name) {
    return '$name के साथ जुड़ें?';
  }

  @override
  String get confirmBody =>
      'आप दोनों को एक-दूसरे के कैरेक्टर, पल और जवाब दिखेंगे, और यह भी कि वे कब भेजे गए। फ़ोन देखने वाला कोई भी उसका विजेट देख सकता है।';

  @override
  String get confirmNoLocation => 'न लोकेशन, न “आख़िरी बार देखा गया”';

  @override
  String get confirmAnytime => 'कभी भी अलग होना मुमकिन';

  @override
  String get confirmYes => 'जोड़ी पक्की करें';

  @override
  String get confirmNo => 'मना करें';

  @override
  String confirmWaiting(String name) {
    return 'आपने हाँ कह दी। $name का इंतज़ार है…';
  }

  @override
  String get you => 'आप';

  @override
  String get togetherTitle => 'अब आप दोनों साथ हैं!';

  @override
  String get togetherBody => 'खिड़की के पास की यह जगह अब आपकी है।';

  @override
  String get togetherHello => 'पहला हैलो भेजें';

  @override
  String get statusAwake => 'नींद खुल गई';

  @override
  String get statusSleeping => 'सोने का समय';

  @override
  String get statusBusy => 'अभी व्यस्त हूँ';

  @override
  String get statusMissingYou => 'याद आ रही है';

  @override
  String get statusFreeForCall => 'कॉल के लिए फ़्री';

  @override
  String get statusUnknown => 'एक पल साझा किया';

  @override
  String get statusNone => 'कोई पल साझा नहीं';

  @override
  String get sayAwake => 'नींद खुल गई!';

  @override
  String get saySleeping => 'शुभ रात्रि';

  @override
  String get sayBusy => 'अभी व्यस्त हूँ';

  @override
  String get sayMissingYou => 'तुम्हारी याद आ रही है';

  @override
  String get sayFreeForCall => 'कॉल करें?';

  @override
  String get sayOnMyWay => 'रास्ते में हूँ!';

  @override
  String get sayTravelling => 'सफ़र में हूँ';

  @override
  String get sayNeedHug => 'एक झप्पी चाहिए';

  @override
  String get sayLoveYou => 'तुमसे प्यार है';

  @override
  String get sayEating => 'खाना चल रहा है';

  @override
  String get sayNone => 'अभी कोई पल नहीं';

  @override
  String get sayHug => 'तुम्हारे लिए झप्पी!';

  @override
  String get sayHi => 'हाय!';

  @override
  String get sayKiss => 'तुम्हारे लिए किस!';

  @override
  String get sayMissYouToo => 'मुझे भी याद आ रही है!';

  @override
  String get sayFreeNow => 'अब फ़्री हूँ!';

  @override
  String get gestureMissYouToo => 'मुझे भी याद';

  @override
  String get gestureHug => 'झप्पी';

  @override
  String get gestureHi => 'हाय';

  @override
  String get gestureKiss => 'किस';

  @override
  String get gestureFreeNow => 'अब फ़्री';

  @override
  String get gestureBusyNow => 'अभी व्यस्त';

  @override
  String get sendMissYouToo => 'मुझे भी याद आ रही है';

  @override
  String get sendHug => 'झप्पी भेजें';

  @override
  String get sendHi => 'हाय कहें';

  @override
  String get sendKiss => 'किस भेजें';

  @override
  String get sendFreeNow => 'अब फ़्री हूँ';

  @override
  String get sendBusyNow => 'अभी व्यस्त हूँ';

  @override
  String receivedMissYouToo(String name) {
    return '$name को भी आपकी याद आ रही है';
  }

  @override
  String receivedHi(String name) {
    return '$name की तरफ़ से हाय';
  }

  @override
  String receivedHug(String name) {
    return '$name ने आपको झप्पी भेजी';
  }

  @override
  String receivedKiss(String name) {
    return '$name ने आपको किस भेजी';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name अब फ़्री हैं';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name अभी व्यस्त हैं';
  }

  @override
  String receivedUnknown(String name) {
    return '$name को आपका ख़याल आया';
  }

  @override
  String until(String time) {
    return '$time तक';
  }

  @override
  String lastUpdated(String time) {
    return 'ऑफ़लाइन · आख़िरी अपडेट $time';
  }

  @override
  String sendLove(String name) {
    return '$name को प्यार भेजें';
  }

  @override
  String fromPartner(String name) {
    return '$name की तरफ़ से';
  }

  @override
  String sentTo(String name) {
    return '$name को भेज दिया';
  }

  @override
  String get editCharacter => 'मेरा कैरेक्टर बदलें';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count घंटे', one: '1 घंटा');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count मिनट';
  }

  @override
  String get pausedBanner => 'साझा करना रुका हुआ है। इसे सेटिंग्स में फिर शुरू करें।';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'इस फ़ोन पर छिपाएँ';

  @override
  String get settingsPrivacy => 'साझा करना';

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
  String get settingsPause => 'साझा करना रोकें';

  @override
  String get settingsPauseBody =>
      'अभी साझा किया पल वापस ले लेता है और नए पल रोकता है। पार्टनर को बस आपका कैरेक्टर दिखता है।';

  @override
  String get settingsAccount => 'अकाउंट';

  @override
  String disconnect(String name) {
    return '$name से अलग हों';
  }

  @override
  String disconnectTitle(String name) {
    return '$name से अलग हों?';
  }

  @override
  String get disconnectBody =>
      'दोनों के लिए साझा करना बंद हो जाता है और साझा किए पल मिट जाते हैं। दूसरे फ़ोन पर रिफ़्रेश होने तक पिछली तस्वीर दिख सकती है। फिर जुड़ने के लिए दोनों की नई हाँ चाहिए।';

  @override
  String get disconnectYes => 'अलग हों';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get deleteAccount => 'मेरा अकाउंट मिटाएँ';

  @override
  String get deleteTitle => 'अपना अकाउंट मिटाएँ?';

  @override
  String get deleteBody =>
      'आपकी जोड़ी दोनों के लिए तुरंत ख़त्म हो जाती है और हर जगह से लॉग आउट हो जाता है। 7 दिन बाद आपका ईमेल पता, कैरेक्टर और बाकी सब मिटा दिया जाता है।\n\nमन बदल गया? उससे पहले फिर साइन इन करें और अकाउंट बना रहेगा। जोड़ी फिर से बनानी होगी।';

  @override
  String get deleteSendCode => 'मुझे कोड ईमेल करें';

  @override
  String get deleteCodeSent => 'हमने आपके ईमेल पर एक कोड भेजा है। अकाउंट मिटाने के लिए उसे डालें।';

  @override
  String get deleteDone => 'आपका अकाउंट 7 दिन में मिट जाएगा। रखना हो तो उससे पहले साइन इन करें।';

  @override
  String get deleteCancelled => 'फिर से स्वागत है! आपका अकाउंट बना रहेगा।';

  @override
  String get errorOffline => 'लगता है इंटरनेट नहीं है। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get errorNotSent => 'साझा नहीं हो पाया। कुछ भी नहीं भेजा गया, फिर कोशिश करें।';

  @override
  String get errorCode => 'कोड ग़लत है या उसका समय निकल गया है।';

  @override
  String get errorTooMany => 'बहुत बार कोशिश हो गई। कुछ मिनट रुकें।';

  @override
  String get errorSlow => 'सामान्य से ज़्यादा समय लग रहा है, अपना ईमेल देखें';

  @override
  String get errorMail => 'ईमेल नहीं भेजा जा सका। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get errorInviteClosed => 'यह कोड अब काम नहीं करता। नया कोड माँगें।';

  @override
  String get errorOwnInvite => 'यह आपका अपना कोड है। इसे पार्टनर को भेजें।';

  @override
  String get errorAlreadyPaired => 'आप दोनों में से कोई पहले से किसी के साथ जुड़ा है।';

  @override
  String get errorPaused => 'साझा करना रुका हुआ है। पहले इसे सेटिंग्स में शुरू करें।';

  @override
  String get errorMomentPassed => 'वह पल बीत चुका है।';

  @override
  String get errorStatusChanged => 'आपका पल किसी दूसरे फ़ोन पर बदला गया। देखकर फिर कोशिश करें।';

  @override
  String get errorOther => 'कुछ गड़बड़ हो गई। फिर कोशिश करें।';

  @override
  String get welcomeTitle => 'थोड़ा और पास,\nदूर रहकर भी।';

  @override
  String get welcomeBody => 'एक चुपचाप “तुम्हारी याद आ रही है” सीधे पार्टनर की होम स्क्रीन पर भेजें।';

  @override
  String get welcomeGuest => 'मेहमान बनकर देखें';

  @override
  String get welcomeStart => 'अकाउंट बनाएँ';

  @override
  String get welcomeHaveAccount => 'पहले से अकाउंट है?';

  @override
  String get welcomeSignIn => 'साइन इन';

  @override
  String get tabHome => 'होम';

  @override
  String get tabWidgets => 'विजेट';

  @override
  String get tabPersonalize => 'सजाएँ';

  @override
  String previewPartner(String name) {
    return '$name, इस झलक में आपके साथी';
  }

  @override
  String previewWith(String name) {
    return '$name के साथ झलक';
  }

  @override
  String get previewNote => 'कुछ भी नहीं भेजा जाता।';

  @override
  String get previewNext => 'दूसरा देखें';

  @override
  String get previewConnect => 'पार्टनर से जुड़ें';

  @override
  String get previewOnly => 'सिर्फ़ झलक · कुछ नहीं भेजा गया';

  @override
  String get previewReset => 'झलक रीसेट करें';

  @override
  String get previewExit => 'झलक बंद करें';

  @override
  String get previewSettings => 'झलक';

  @override
  String get previewHelp => 'अभी बिना अकाउंट के सब देखा जा सकता है। यहाँ जो भी आज़माएँ, इसी फ़ोन पर रहता है।';

  @override
  String get previewContinue => 'देखना जारी रखें';

  @override
  String get needsPartnerBody =>
      'इसके लिए आप दोनों चाहिए। अपने ख़ास को बुलाएँ, फिर आपके पल और झप्पियाँ एक-दूसरे के फ़ोन तक पहुँचेंगी।';

  @override
  String get needsAccountTitle => 'असली शुरुआत करें?';

  @override
  String get needsAccountBody => 'अकाउंट बनाएँ या साइन इन करें, फिर अपने ख़ास को बुलाएँ। झलक से कुछ भी नहीं भेजा जाता।';

  @override
  String get explore => 'पहले देख लें';

  @override
  String get keepLookTitle => 'झलक वाला रूप रखें?';

  @override
  String get keepLookBody => 'देखते समय आपने रंग और कमरा चुना था। क्या इस अकाउंट के लिए भी वही रखें?';

  @override
  String get keepLookYes => 'वही रखें';

  @override
  String get keepLookNo => 'नया शुरू करें';

  @override
  String get statusInMeeting => 'मीटिंग में';

  @override
  String get statusStudying => 'पढ़ाई चल रही है';

  @override
  String get statusFocusing => 'पूरा ध्यान काम पर';

  @override
  String get statusOnMyWay => 'रास्ते में';

  @override
  String get statusTravelling => 'सफ़र में';

  @override
  String get statusTakingBreak => 'ब्रेक पर';

  @override
  String get statusNeedHug => 'झप्पी चाहिए';

  @override
  String get statusThinkingOfYou => 'तुम्हारा ख़याल';

  @override
  String get statusLoveYou => 'तुमसे प्यार है';

  @override
  String get statusEating => 'खाना चल रहा है';

  @override
  String get statusWorkingOut => 'कसरत चल रही है';

  @override
  String get statusWatching => 'शो चल रहा है';

  @override
  String get statusGaming => 'गेम चल रहा है';

  @override
  String get statusUnwell => 'तबीयत ठीक नहीं';

  @override
  String get agoNow => 'अभी-अभी';

  @override
  String agoSeconds(int count) {
    return '$count सेकंड पहले';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count मिनट पहले', one: '1 मिनट पहले');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count घंटे पहले', one: '1 घंटा पहले');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'कल';

  @override
  String agoSecondsSpoken(int count) {
    return '$count सेकंड पहले';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count मिनट पहले', one: '1 मिनट पहले');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count घंटे पहले', one: '1 घंटा पहले');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return '$time बाकी';
  }

  @override
  String tomorrowAt(String time) {
    return 'कल $time';
  }

  @override
  String get momentsTitle => 'पल';

  @override
  String get groupTogether => 'साथ';

  @override
  String get groupFocus => 'ध्यान';

  @override
  String get groupDaily => 'रोज़';

  @override
  String get yourMoment => 'आपका पल';

  @override
  String get shareMoment => 'एक पल साझा करें';

  @override
  String get firstMoment => 'अपना पहला पल साझा करें';

  @override
  String get seeAll => 'सब देखें';

  @override
  String get shareMissingYou => 'याद आई';

  @override
  String get shareFreeForCall => 'कॉल करें?';

  @override
  String get shareSleeping => 'शुभ रात्रि';

  @override
  String get shareWatching => 'शो';

  @override
  String get shareUnwell => 'बीमार';

  @override
  String get nothingYet => 'अभी कोई पल नहीं';

  @override
  String minutesShort(int count) {
    return '$count मि.';
  }

  @override
  String hoursShort(int count) {
    return '$count घं.';
  }

  @override
  String get howLong => 'कितनी देर के लिए?';

  @override
  String get untilWhen => 'कब तक?';

  @override
  String get custom => 'अपना समय';

  @override
  String get customMinutes => 'मिनट, 5 से 1440 तक';

  @override
  String visibleTo(String time, String name) {
    return '$time तक · $name को दिखेगा';
  }

  @override
  String get share => 'साझा करें';

  @override
  String addMinutes(int count) {
    return '+$count मिनट';
  }

  @override
  String get changeEnd => 'ख़त्म होने का समय बदलें';

  @override
  String get endNow => 'अभी ख़त्म करें';

  @override
  String replaceTitle(String moment) {
    return '“$moment” को बदलें?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'एक समय में एक ही पल साझा होता है। $name को इसकी जगह “$next” दिखेगा।';
  }

  @override
  String get replaceYes => 'बदलें';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'पल ख़त्म हुआ';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'अब $time तक';
  }

  @override
  String get widgetsTitle => 'विजेट';

  @override
  String widgetsBody(String name) {
    return '$name आपकी होम स्क्रीन पर। तस्वीर फ़ोन के रिफ़्रेश होने पर बदलती है, इसमें कुछ समय लग सकता है।';
  }

  @override
  String get widgetAdd => 'विजेट जोड़ें';

  @override
  String get widgetCustomize => 'विजेट सजाएँ';

  @override
  String get widgetLater => 'बाद में';

  @override
  String get widgetSmall => 'छोटा';

  @override
  String get widgetWide => 'चौड़ा';

  @override
  String get widgetSize => 'आकार';

  @override
  String get widgetColor => 'रंग';

  @override
  String get widgetSignature => 'मूल';

  @override
  String get widgetMatchApp => 'ऐप जैसा';

  @override
  String get widgetMatchMoment => 'पल जैसा';

  @override
  String get widgetOnHome => 'आपकी होम स्क्रीन पर';

  @override
  String get widgetNew => 'नया विजेट';

  @override
  String get widgetDesign => 'डिज़ाइन';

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
  String get widgetApplied => 'सेव हो गया। विजेट फिर से बन रहा है।';

  @override
  String get widgetAsked => 'फ़ोन पूछ रहा है कि इसे जोड़ना है या नहीं।';

  @override
  String get widgetPlaced => 'यह आपकी होम स्क्रीन पर है';

  @override
  String get widgetManual =>
      '1. होम स्क्रीन की ख़ाली जगह पर दबाकर रखें।\n2. “विजेट” पर टैप करें और Moly ढूँढें।\n3. विजेट को खींचकर अपनी जगह पर रखें।\nफिर उसका डिज़ाइन यहाँ चुनें।';

  @override
  String get widgetManualIos =>
      'आपके विजेट यहाँ चुने गए रूप में दिखते हैं। सिर्फ़ एक को बदलना हो, तो उसे दबाकर रखें और Edit Widget पर टैप करें।';

  @override
  String get widgetManualTitle => 'ख़ुद जोड़ें';

  @override
  String get widgetName => 'प्यार का नाम दिखाएँ';

  @override
  String get widgetDays => 'सालगिरह दिखाएँ';

  @override
  String get widgetDaysBody => 'चौड़े विजेट पर';

  @override
  String get widgetCalm => 'कम सजावट';

  @override
  String get widgetHideBody => 'हर Moly विजेट पर पार्टनर की जगह एक दिल दिखता है। साझा करना पहले की तरह चलता रहता है।';

  @override
  String widgetHint(String name) {
    return 'Moly खोले बिना $name को देखें।';
  }

  @override
  String get designPinkHeart => 'गुलाबी दिल';

  @override
  String get designMoonlight => 'चाँदनी';

  @override
  String get designBloom => 'फूल';

  @override
  String get designPostcard => 'पोस्टकार्ड';

  @override
  String get designSimple => 'सादा';

  @override
  String get designWindowSeat => 'खिड़की के पास';

  @override
  String get designLoveLetter => 'प्रेम पत्र';

  @override
  String get designStorybook => 'कहानी की किताब';

  @override
  String get designHeartLocket => 'दिल वाला लॉकेट';

  @override
  String get designNightGarden => 'रात का बगीचा';

  @override
  String get personalizeTitle => 'इसे अपना बनाएँ';

  @override
  String get personalizeBody => 'सिर्फ़ यह फ़ोन बदलता है। पार्टनर का रूप वैसा ही रहता है।';

  @override
  String get personalizeHint => 'रंग, कमरे और पोस्टकार्ड, सिर्फ़ इस फ़ोन के लिए।';

  @override
  String get personalizeOpen => 'सजाएँ';

  @override
  String get previewHome => 'होम';

  @override
  String get previewPostcard => 'पोस्टकार्ड';

  @override
  String get previewWidget => 'विजेट';

  @override
  String get themes => 'थीम';

  @override
  String get themeBlush => 'ब्लश';

  @override
  String get themeLavender => 'लैवेंडर';

  @override
  String get themeSage => 'सेज';

  @override
  String get themeMidnight => 'आधी रात';

  @override
  String get themePicnic => 'पीच पिकनिक';

  @override
  String get themeCafe => 'बारिश और कैफ़े';

  @override
  String get themeRose => 'गुलाब बाग';

  @override
  String get themeStarglow => 'तारों की चमक';

  @override
  String get themeCherry => 'चेरी ब्लॉसम';

  @override
  String get themeOcean => 'समुद्री हवा';

  @override
  String get themeAutumn => 'पतझड़ के ख़त';

  @override
  String get themeWinter => 'सर्दी की चमक';

  @override
  String get frames => 'पोस्टकार्ड';

  @override
  String get framePaper => 'काग़ज़';

  @override
  String get frameHeart => 'दिल';

  @override
  String get framePearl => 'मोती';

  @override
  String get frameRibbon => 'रिबन';

  @override
  String get brightness => 'हल्का और गहरा';

  @override
  String get brightnessSystem => 'फ़ोन जैसा';

  @override
  String get brightnessLight => 'हल्का';

  @override
  String get brightnessDark => 'गहरा';

  @override
  String get rooms => 'बैकग्राउंड';

  @override
  String get roomTheme => 'थीम का कमरा';

  @override
  String get roomDay => 'शाम को चाँदनी वाला कमरा';

  @override
  String get roomDayBody => 'इस फ़ोन की घड़ी से शाम 7 से सुबह 6 बजे तक।';

  @override
  String get accent => 'अपना ख़ास रंग';

  @override
  String get accentNone => 'थीम का रंग';

  @override
  String get accentUnfit => 'यह रंग यहाँ पढ़ने में मुश्किल होगा। थोड़ा गहरा या हल्का आज़माएँ।';

  @override
  String get characters => 'कैरेक्टर';

  @override
  String get charactersBody => 'आपका अपना छोटा रूप। पार्टनर को यह दिखता है।';

  @override
  String get shortcuts => 'शॉर्टकट';

  @override
  String get shortcutsBody =>
      'ये होम पर सबसे पहले आते हैं। क्रम बदलने के लिए खींचें, हटाने के लिए बाईं ओर स्वाइप करें।';

  @override
  String get shortcutAdd => 'शॉर्टकट जोड़ें';

  @override
  String get shortcutChange => 'शॉर्टकट बदलें';

  @override
  String get shortcutRemove => 'हटाएँ';

  @override
  String get shortcutPick => 'अपने पसंदीदा चुनें';

  @override
  String shortcutPickBody(int count, int most) {
    return 'होम पर $most में से $count जगहें';
  }

  @override
  String get ownTitle => 'आपके अपने';

  @override
  String get ownNew => 'नया';

  @override
  String get ownPage => 'आपका अपना पल';

  @override
  String get ownPictures => 'तस्वीरें';

  @override
  String get ownEmoji => 'इमोजी';

  @override
  String get ownAnyEmoji => 'कोई और इमोजी';

  @override
  String get ownHint => 'खाना बन रहा है';

  @override
  String get ownMade => 'इसे होम पर पिन करें या क्रम बदलें।';

  @override
  String get ownDeleteBody => 'यह आपके होम से भी हट जाएगा।';

  @override
  String get ownEdit => 'पल बदलें';

  @override
  String get usualLength => 'आम तौर पर कितनी देर';

  @override
  String get favoriteReply => 'पसंदीदा जवाब';

  @override
  String get favoriteReplyNone => 'जो ठीक लगे';

  @override
  String get presets => 'मेरे रूप';

  @override
  String presetsBody(int count, int limit) {
    return '$limit में से $count सेव हैं';
  }

  @override
  String get presetSave => 'यह रूप सेव करें';

  @override
  String get presetName => 'नाम';

  @override
  String get presetRename => 'नाम बदलें';

  @override
  String get presetDelete => 'मिटाएँ';

  @override
  String presetOptions(String name) {
    return '$name के विकल्प';
  }

  @override
  String presetLimit(int limit) {
    return 'आपके $limit रूप सेव हैं। बड़े प्लान में और जगह है।';
  }

  @override
  String get presetReadOnly => 'आपके पुराने प्लान से रखा गया। इसे इस्तेमाल किया या मिटाया जा सकता है।';

  @override
  String get presetDeleteBody => 'सिर्फ़ यह सेव किया रूप हटेगा। Moly अभी जैसा दिखता है वैसा ही रहेगा।';

  @override
  String presetDeleteTitle(String name) {
    return '“$name” मिटाएँ?';
  }

  @override
  String get schedule => 'समय-सारणी';

  @override
  String scheduleBody(int count) {
    return 'दिन के किसी समय पर सेव किया रूप अपने आप लगे। ज़्यादा से ज़्यादा $count।';
  }

  @override
  String get scheduleActive =>
      'अभी आपकी समय-सारणी रूप चुन रही है। यहाँ लागू किया गया रूप समय-सारणी ख़ाली होने पर दिखेगा।';

  @override
  String get scheduleAdd => 'समय जोड़ें';

  @override
  String get scheduleNeedsPreset => 'पहले एक रूप सेव करें';

  @override
  String get apply => 'लागू करें';

  @override
  String get applied => 'इस फ़ोन पर सेव हो गया';

  @override
  String get reset => 'रीसेट करें';

  @override
  String get resetTitle => 'Moly का रूप रीसेट करें?';

  @override
  String get resetBody => 'रंग, कमरा, पोस्टकार्ड और शॉर्टकट शुरुआत जैसे हो जाएँगे। सेव किए रूप बने रहेंगे।';

  @override
  String includedIn(String plan) {
    return '$plan में शामिल';
  }

  @override
  String lockedApply(String plan) {
    return 'इस रूप में $plan की कोई चीज़ है। इसे यहाँ देखा जा सकता है।';
  }

  @override
  String get seePlans => 'प्लान देखें';

  @override
  String get plans => 'प्लान';

  @override
  String get plansTitle => 'आप दोनों के लिए सही प्लान चुनें';

  @override
  String get plansBody => 'आपको जोड़ने वाली हर चीज़ दोनों के लिए मुफ़्त है। प्लान सिर्फ़ सजाने के और तरीक़े देते हैं।';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'कुछ नहीं देना';

  @override
  String get planFreeBody => 'सभी पल, टाइमर, जवाब, जोड़ी और प्राइवेसी। दोनों तस्वीर वाले विजेट।';

  @override
  String get planMonthly => 'हर महीने';

  @override
  String get planYearly => 'हर साल';

  @override
  String planInstead(String price, String before) {
    return '$price, बारह अलग-अलग महीनों के $before की जगह';
  }

  @override
  String planSave(int percent) {
    return '$percent% बचाएँ';
  }

  @override
  String get planOnce => 'एक बार दें, हमेशा रखें';

  @override
  String planOncePrice(String price) {
    return '$price एक बार';
  }

  @override
  String planPerMonth(String price) {
    return '$price हर महीने';
  }

  @override
  String planPerYear(String price) {
    return '$price हर साल';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets विजेट डिज़ाइन, $themes थीम, $rooms कमरे';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits मेल खाते कपड़े, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(
      presets,
      locale: localeName,
      other: '$presets सेव किए रूप',
      one: '1 सेव किया रूप',
    );
    return '$frames पोस्टकार्ड, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'अपना ख़ास रंग और रूपों की समय-सारणी';

  @override
  String get planLifetime => 'Pro की हर चीज़, हमेशा के लिए';

  @override
  String get planCovers => 'आप दोनों के लिए';

  @override
  String planAll(String plan) {
    return '$plan की हर चीज़';
  }

  @override
  String planMoreThemes(int count) {
    return '$count और थीम, हर एक का अपना कमरा';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames और पोस्टकार्ड और $outfits पैटर्न वाले कपड़े';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count और विजेट डिज़ाइन';
  }

  @override
  String planMorePresets(int count) {
    return '$count तक सेव किए रूप';
  }

  @override
  String get planNoSubscription => 'एक बार का भुगतान, कोई सब्सक्रिप्शन नहीं';

  @override
  String get planWidgets => 'विजेट डिज़ाइन';

  @override
  String get planCompare => 'आमने-सामने';

  @override
  String get planCompareNote => 'Lifetime में Pro की हर चीज़ है।';

  @override
  String get planRowMonth => 'महीने का दाम';

  @override
  String get planRowYear => 'साल का दाम';

  @override
  String get planRowMoments => 'पल, जवाब और जोड़ी';

  @override
  String get planRowWidgets => 'विजेट डिज़ाइन';

  @override
  String get planRowThemes => 'थीम और कमरे';

  @override
  String get planRowFrames => 'पोस्टकार्ड';

  @override
  String get planRowPresets => 'सेव किए रूप';

  @override
  String get planHas => 'हाँ';

  @override
  String get planHasNot => 'नहीं';

  @override
  String get planOffShort => 'अभी बिक्री पर नहीं। दाम बदल सकते हैं।';

  @override
  String get planOpenPersonalize => '“सजाएँ” में आज़माएँ';

  @override
  String get planCurrent => 'आपका प्लान';

  @override
  String get planThroughPartner => 'पार्टनर के प्लान में शामिल';

  @override
  String get planPending => 'आपकी ख़रीद स्टोर के जवाब का इंतज़ार कर रही है।';

  @override
  String get planGrace => 'स्टोर प्लान रिन्यू नहीं कर पाया। कोशिश जारी है, तब तक प्लान चलता रहेगा।';

  @override
  String planCanceled(String date) {
    return 'रिन्यू नहीं होगा। $date तक आपका है।';
  }

  @override
  String planUntil(String date) {
    return '$date को रिन्यू होगा।';
  }

  @override
  String get planEnded => 'आपका प्लान ख़त्म हो गया। आपकी पसंद सेव है और रिन्यू करने पर लौट आएगी।';

  @override
  String planBuy(String plan) {
    return '$plan लें';
  }

  @override
  String get planKeepFree => 'Free ही रखें';

  @override
  String get planOff => 'अभी बिक्री पर नहीं। “सजाएँ” में हर रूप अभी आज़माया जा सकता है।';

  @override
  String get planTest => 'टेस्ट दुकान। असली पैसे नहीं।';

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
  String get planRestore => 'पुरानी ख़रीद वापस लाएँ';

  @override
  String get planRestored => 'आपकी ख़रीद अप-टू-डेट है';

  @override
  String get planNothing => 'इस अकाउंट की कोई ख़रीद नहीं मिली';

  @override
  String get planTerms =>
      'सब्सक्रिप्शन तब तक रिन्यू होता है जब तक आप उसे स्टोर में रद्द न करें, अगले भुगतान से कम से कम एक दिन पहले। ख़रीद आपकी है। जोड़ी रहने तक पार्टनर भी शामिल हैं।';

  @override
  String get planLifetimeNote =>
      'पहले से सब्सक्रिप्शन है? Lifetime लेने से वह रद्द नहीं होता। उसे स्टोर में ख़त्म करें।';

  @override
  String get planLifetimeRunning =>
      'आपका एक सब्सक्रिप्शन चल रहा है। Lifetime उसे रद्द नहीं करता, इसलिए उसे स्टोर में भी ख़त्म करें।';

  @override
  String get planNeedsAccount => 'पहले साइन इन करें, ताकि प्लान आपका रहे';

  @override
  String get planTestTitle => 'टेस्ट ख़रीद';

  @override
  String planTestBody(String plan) {
    return 'यह एक टेस्ट सर्वर है। $plan बिना पैसे दिए चालू हो जाता है।';
  }

  @override
  String get planPrivacy => 'हम सिर्फ़ ख़रीद का संदर्भ और उसकी आख़िरी तारीख़ रखते हैं, भुगतान की जानकारी नहीं।';

  @override
  String get settingsAppearance => 'रूप और विजेट';

  @override
  String get settingsAccessibility =>
      'अक्षरों का आकार, कॉन्ट्रास्ट और कम हलचल फ़ोन की सेटिंग्स से आते हैं। Moly के रंग हर थीम में पढ़ने लायक रहते हैं।';

  @override
  String get settingsLicences => 'लाइसेंस';

  @override
  String settingsVersion(String version) {
    return 'वर्शन $version';
  }

  @override
  String get legalTerms => 'इस्तेमाल की शर्तें';

  @override
  String get legalPrivacy => 'प्राइवेसी पॉलिसी';

  @override
  String legalVersion(String date) {
    return '$date का वर्शन';
  }

  @override
  String get legalKeep => 'कॉपी सेव करें या भेजें';

  @override
  String get legalDraft => 'यह एक ड्राफ़्ट है। दोहरे कोष्ठकों वाली जानकारी अभी बाकी है।';

  @override
  String agreeTerms(int age, String terms) {
    return 'मेरी उम्र कम से कम $age साल है और मुझे $terms मंज़ूर हैं।';
  }

  @override
  String get agreeMissing => 'आगे बढ़ने के लिए बॉक्स पर निशान लगाएँ';

  @override
  String get settingsAbout => 'जानकारी';

  @override
  String get language => 'भाषा';

  @override
  String get legalEnglish => 'यह लेख सिर्फ़ अंग्रेज़ी में है।';

  @override
  String get guide => 'Moly कैसे काम करता है';

  @override
  String get guideSkip => 'छोड़ें';

  @override
  String get guideNext => 'आगे';

  @override
  String get guideHow => 'कैसे करें, दिखाएँ';

  @override
  String get guideOpen => 'विजेट खोलें';

  @override
  String get guideShareBody => 'एक टैप से पार्टनर को पता चलता है कि आप कैसे हैं।';

  @override
  String get guideLove => 'थोड़ा प्यार भेजें';

  @override
  String get guideLoveBody => 'झप्पी, किस या बस एक हाय।';

  @override
  String get guideHold => 'दबाकर रखें';

  @override
  String get guideHoldBody => 'होम स्क्रीन की किसी ख़ाली जगह पर।';

  @override
  String get guideEdit => 'ब्रश पर टैप करें';

  @override
  String get guideEditBody => 'कुछ iPhone पर वहाँ Edit लिखा होता है।';

  @override
  String get guideMenu => 'Add Widget चुनें';

  @override
  String get guideMenuBody => 'यह सबसे ऊपर है।';

  @override
  String get guideFind => 'Moly ढूँढें';

  @override
  String get guideFindBody => 'नाम लिखें, फिर उस पर टैप करें।';

  @override
  String get guideSize => 'आकार चुनें';

  @override
  String get guideSizeBody => 'स्वाइप करें, फिर Add Widget पर टैप करें।';

  @override
  String get guideAdd => '“विजेट जोड़ें” दबाएँ';

  @override
  String get guideAddBody => 'Moly में, विजेट वाले पेज पर।';

  @override
  String get guideAsk => 'होम स्क्रीन पर जोड़ें';

  @override
  String get guideAskBody => 'फ़ोन एक बार पूछता है। बस इतना ही।';

  @override
  String get errorPlan => 'यह आपके प्लान में नहीं है।';

  @override
  String get togetherFor => 'साथ हुए';

  @override
  String get togetherSinceToday => 'आज से साथ';

  @override
  String get today => 'आज';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count दिन', one: '1 दिन');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count साल', one: '1 साल');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days दिन';
  }

  @override
  String yearsShort(int years) {
    return '$years साल';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years साल $days दिन';
  }

  @override
  String get anniversaryAdd => 'सालगिरह जोड़ें';

  @override
  String get anniversaryChange => 'तारीख़ बदलें';

  @override
  String get anniversaryToday => 'सालगिरह मुबारक';

  @override
  String get anniversaryTitle => 'आप दोनों कब मिले थे?';

  @override
  String anniversarySaved(String name) {
    return 'आपके और $name के लिए सेव हो गया';
  }

  @override
  String get anniversaryRemoved => 'सालगिरह हटा दी गई';

  @override
  String get remove => 'हटाएँ';

  @override
  String get save => 'सेव करें';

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
  String get errorLimit => 'एक पल ज़्यादा से ज़्यादा 24 घंटे का हो सकता है।';

  @override
  String get errorEnd => 'वह समय बीत चुका है।';

  @override
  String get errorBillingOff => 'ख़रीदना अभी चालू नहीं है।';

  @override
  String get errorPurchase => 'हम उस ख़रीद की पुष्टि नहीं कर पाए। कुछ नहीं बदला।';

  @override
  String get widgetDescription => 'पार्टनर का कैरेक्टर और साझा किया गया पल। फ़ोन के रिफ़्रेश होने पर बदलता है।';

  @override
  String get widgetOpen => 'Moly खोलें';

  @override
  String get hugSent => 'झप्पी भेज दी';

  @override
  String get hiSent => 'हाय भेज दिया';

  @override
  String sharedAt(String time) {
    return '$time बजे साझा किया';
  }

  @override
  String togetherDays(int days) {
    return '$days दिन से साथ';
  }

  @override
  String togetherYears(int years) {
    return '$years साल से साथ';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '$years साल $days दिन से साथ';
  }

  @override
  String get agoAfter => ' पहले';

  @override
  String get widgetAsChosen => 'जैसा Moly में चुना';

  @override
  String get widgetLook => 'रूप';

  @override
  String get widgetLookBody => 'इस विजेट का डिज़ाइन और रंग चुनें।';
}
