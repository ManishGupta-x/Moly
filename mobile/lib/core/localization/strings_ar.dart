// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class StringsAr extends Strings {
  StringsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'لحظات حب صغيرة.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get back => 'رجوع';

  @override
  String get done => 'تم';

  @override
  String get settings => 'الإعدادات';

  @override
  String get signUpTitle => 'الانضمام إلى Moly';

  @override
  String get signInTitle => 'أهلًا بعودتك';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'سنرسل إليك رمزًا من 6 أرقام.';

  @override
  String get emailHelpMore => 'لا حاجة إلى كلمة مرور.';

  @override
  String get clear => 'مسح';

  @override
  String get emailInvalid => 'لا يبدو هذا بريدًا إلكترونيًا.';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get codeTitle => 'رسالة في بريدك';

  @override
  String get codeHelp => 'رمز من 6 أرقام أرسلناه إلى';

  @override
  String get codeMissing => 'لم يصل الرمز؟';

  @override
  String get codeResend => 'إعادة إرسال الرمز';

  @override
  String get codeChangeEmail => 'تغيير البريد';

  @override
  String get nameTitle => 'ما اسمك؟';

  @override
  String get nameHelp => 'الاسم الذي سيراه نصفك الآخر\nفي Moly.';

  @override
  String get nameLabel => 'الاسم أو اللقب';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'يمكن تغييره لاحقًا.';

  @override
  String get nameSubmit => 'إنشاء حساب';

  @override
  String stepOf(int step, int count) {
    return '$step من $count';
  }

  @override
  String get codeLabel => 'رمز التحقق';

  @override
  String get codeSubmit => 'تأكيد البريد';

  @override
  String get codeAgain => 'إرسال رمز جديد';

  @override
  String get codeResent => 'رمز جديد في الطريق';

  @override
  String get characterTitle => 'شخصيتك الصغيرة';

  @override
  String get characterHint => 'هكذا ستظهر صورتك على الهاتف الآخر.';

  @override
  String get nicknameLabel => 'اللقب';

  @override
  String get nicknameMissing => 'بماذا يناديك نصفك الآخر؟';

  @override
  String get optionBase => 'الشخصية';

  @override
  String get optionSkin => 'البشرة';

  @override
  String get optionHairColor => 'الشعر';

  @override
  String get optionOutfitColor => 'الملابس';

  @override
  String get outfitSets => 'ملابس منقوشة';

  @override
  String get outfitSetsBody => 'تناسب السمات. نصفك الآخر يرى ملابسك.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number من $count';
  }

  @override
  String get characterSave => 'هذه صورتي';

  @override
  String get pairTitle => 'لقاء الاثنين';

  @override
  String get pairBody => 'Moly لكما أنتما الاثنين فقط. يلزم الارتباط موافقة الطرفين.';

  @override
  String get pairCreate => 'إنشاء دعوة';

  @override
  String get pairHaveCode => 'لدي رمز';

  @override
  String get pairCodeLabel => 'رمز الدعوة';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'انضمام';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'انتهى الارتباط السابق على هذا الهاتف. يُرجى إبقاء Moly مفتوحًا حتى يعود الاتصال، لينتهي لدى الطرفين.';

  @override
  String get needsPartnerTitle => 'نصفك الآخر أولًا';

  @override
  String get inviteTitle => 'دعوة نصفك الآخر';

  @override
  String get inviteBody => 'هذا الرمز للمشاركة. يعمل مرة واحدة لمدة 15 دقيقة.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'رمز الدعوة $code';
  }

  @override
  String get inviteShare => 'مشاركة الرمز';

  @override
  String inviteShareText(String code) {
    return 'صنعت نسخة صغيرة مني لشاشتك الرئيسية. نرتبط على Moly؟ رمزي هو $code';
  }

  @override
  String get inviteWaiting => 'في انتظار إدخال الرمز…';

  @override
  String get inviteCancel => 'إلغاء الدعوة';

  @override
  String get inviteClosedTitle => 'هذه الدعوة مغلقة';

  @override
  String get inviteClosedBody => 'استُخدمت أو أُلغيت أو انتهت مدتها. لم تتم مشاركة أي شيء.';

  @override
  String get inviteFresh => 'البدء من جديد';

  @override
  String confirmTitle(String name) {
    return 'الارتباط مع $name؟';
  }

  @override
  String get confirmBody => 'ستتشاركان الشخصيات واللحظات والردود ووقت إرسالها. من ينظر إلى الهاتف قد يرى الأداة.';

  @override
  String get confirmNoLocation => 'لا موقع ولا «آخر ظهور»';

  @override
  String get confirmAnytime => 'يمكن إنهاء الارتباط في أي وقت';

  @override
  String get confirmYes => 'تأكيد الارتباط';

  @override
  String get confirmNo => 'رفض';

  @override
  String confirmWaiting(String name) {
    return 'تمت موافقتك. في انتظار $name…';
  }

  @override
  String get you => 'أنا';

  @override
  String get togetherTitle => 'أصبحتما معًا!';

  @override
  String get togetherBody => 'هذا الركن قرب النافذة صار لكما.';

  @override
  String get togetherHello => 'إرسال أول تحية';

  @override
  String get statusAwake => 'صحوت';

  @override
  String get statusSleeping => 'وقت النوم';

  @override
  String get statusBusy => 'لدي عمل الآن';

  @override
  String get statusMissingYou => 'اشتقت إليك';

  @override
  String get statusFreeForCall => 'لدي وقت لمكالمة';

  @override
  String get statusUnknown => 'مشاركة لحظة';

  @override
  String get statusNone => 'لا لحظات';

  @override
  String get sayAwake => 'صحوت!';

  @override
  String get saySleeping => 'تصبح على خير';

  @override
  String get sayBusy => 'لدي عمل الآن';

  @override
  String get sayMissingYou => 'اشتقت إليك';

  @override
  String get sayFreeForCall => 'مكالمة؟';

  @override
  String get sayOnMyWay => 'أنا في الطريق!';

  @override
  String get sayTravelling => 'أنا في سفر';

  @override
  String get sayNeedHug => 'أحتاج إلى عناق';

  @override
  String get sayLoveYou => 'أحبك';

  @override
  String get sayEating => 'أتناول الطعام';

  @override
  String get sayNone => 'لا لحظات بعد';

  @override
  String get sayHug => 'عناق لك!';

  @override
  String get sayHi => 'مرحبًا!';

  @override
  String get sayKiss => 'قبلة لك!';

  @override
  String get sayMissYouToo => 'وأنا اشتقت إليك!';

  @override
  String get sayFreeNow => 'لدي وقت الآن!';

  @override
  String get gestureMissYouToo => 'وأنا اشتقت إليك';

  @override
  String get gestureHug => 'عناق';

  @override
  String get gestureHi => 'تحية';

  @override
  String get gestureKiss => 'قبلة';

  @override
  String get gestureFreeNow => 'لدي وقت';

  @override
  String get gestureBusyNow => 'لدي عمل';

  @override
  String get sendMissYouToo => 'وأنا اشتقت إليك';

  @override
  String get sendHug => 'إرسال عناق';

  @override
  String get sendHi => 'إرسال تحية';

  @override
  String get sendKiss => 'إرسال قبلة';

  @override
  String get sendFreeNow => 'لدي وقت الآن';

  @override
  String get sendBusyNow => 'لدي عمل الآن';

  @override
  String receivedMissYouToo(String name) {
    return 'من $name: وأنا اشتقت إليك';
  }

  @override
  String receivedHi(String name) {
    return 'تحية من $name';
  }

  @override
  String receivedHug(String name) {
    return 'وصلك عناق من $name';
  }

  @override
  String receivedKiss(String name) {
    return 'وصلتك قبلة من $name';
  }

  @override
  String receivedFreeNow(String name) {
    return 'من $name: لدي وقت الآن';
  }

  @override
  String receivedBusyNow(String name) {
    return 'من $name: لدي عمل الآن';
  }

  @override
  String receivedUnknown(String name) {
    return 'وصلك شيء من $name';
  }

  @override
  String until(String time) {
    return 'حتى $time';
  }

  @override
  String lastUpdated(String time) {
    return 'بلا اتصال · آخر تحديث $time';
  }

  @override
  String sendLove(String name) {
    return 'بعض الحب إلى $name';
  }

  @override
  String fromPartner(String name) {
    return 'من $name';
  }

  @override
  String sentTo(String name) {
    return 'أُرسل إلى $name';
  }

  @override
  String get editCharacter => 'تعديل شخصيتي';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '$count ساعة',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count د';
  }

  @override
  String get pausedBanner => 'المشاركة متوقفة مؤقتًا. يمكن استئنافها من الإعدادات.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'إخفاء على هذا الهاتف';

  @override
  String get settingsPrivacy => 'المشاركة';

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
  String get settingsPause => 'إيقاف المشاركة مؤقتًا';

  @override
  String get settingsPauseBody => 'يسحب ما تشاركه الآن ويوقف اللحظات الجديدة. نصفك الآخر يرى شخصيتك فقط.';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String disconnect(String name) {
    return 'إنهاء الارتباط مع $name';
  }

  @override
  String disconnectTitle(String name) {
    return 'إنهاء الارتباط مع $name؟';
  }

  @override
  String get disconnectBody =>
      'تتوقف المشاركة لدى الطرفين وتُحذف اللحظات. قد يعرض الهاتف الآخر آخر صورة حتى يتم تحديثه. العودة تحتاج إلى موافقة جديدة من الطرفين.';

  @override
  String get disconnectYes => 'إنهاء الارتباط';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get deleteAccount => 'حذف حسابي';

  @override
  String get deleteTitle => 'حذف حسابك؟';

  @override
  String get deleteBody =>
      'ينتهي ارتباطكما فورًا ويتم تسجيل خروجك من كل مكان. بعد 7 أيام يُمحى بريدك وشخصيتك وكل شيء آخر.\n\nغيّرت رأيك؟ يكفي تسجيل الدخول قبل ذلك ليبقى حسابك. وسيلزم الارتباط من جديد.';

  @override
  String get deleteSendCode => 'إرسال رمز إلى بريدي';

  @override
  String get deleteCodeSent => 'أرسلنا رمزًا إلى بريدك. إدخاله يحذف حسابك.';

  @override
  String get deleteDone => 'سيُمحى حسابك خلال 7 أيام. تسجيل الدخول قبلها يبقيه.';

  @override
  String get deleteCancelled => 'أهلًا بعودتك! حسابك باقٍ.';

  @override
  String get errorOffline => 'يبدو أنه لا يوجد اتصال. تمكن المحاولة بعد قليل.';

  @override
  String get errorNotSent => 'تعذرت المشاركة. لم يُرسل شيء، تمكن المحاولة مرة أخرى.';

  @override
  String get errorCode => 'الرمز خاطئ أو انتهت مدته.';

  @override
  String get errorTooMany => 'محاولات كثيرة. يُرجى الانتظار بضع دقائق.';

  @override
  String get errorSlow => 'يستغرق هذا وقتًا أطول من المعتاد، قد تجد الرمز في بريدك';

  @override
  String get errorMail => 'تعذر إرسال البريد. تمكن المحاولة بعد قليل.';

  @override
  String get errorInviteClosed => 'هذا الرمز لم يعد يعمل. يلزم رمز جديد.';

  @override
  String get errorOwnInvite => 'هذا رمزك أنت. أرسله إلى نصفك الآخر.';

  @override
  String get errorAlreadyPaired => 'أحدكما مرتبط بالفعل بشخص آخر.';

  @override
  String get errorPaused => 'المشاركة متوقفة. يلزم استئنافها من الإعدادات أولًا.';

  @override
  String get errorMomentPassed => 'لقد مرت تلك اللحظة.';

  @override
  String get errorStatusChanged => 'تغيرت لحظتك على هاتف آخر. تمكن المحاولة مرة أخرى.';

  @override
  String get errorOther => 'حدث خطأ ما. تمكن المحاولة مرة أخرى.';

  @override
  String get welcomeTitle => 'أقرب قليلًا،\nحتى من بعيد.';

  @override
  String get welcomeBody => '«اشتقت إليك» هادئة تصل مباشرة إلى الشاشة الرئيسية لنصفك الآخر.';

  @override
  String get welcomeGuest => 'المتابعة كضيف';

  @override
  String get welcomeStart => 'إنشاء حساب';

  @override
  String get welcomeHaveAccount => 'لديك حساب؟';

  @override
  String get welcomeSignIn => 'تسجيل الدخول';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabWidgets => 'الأدوات';

  @override
  String get tabPersonalize => 'التزيين';

  @override
  String previewPartner(String name) {
    return '$name، نصفك الآخر في هذه المعاينة';
  }

  @override
  String previewWith(String name) {
    return 'معاينة مع $name';
  }

  @override
  String get previewNote => 'لا يُرسل أي شيء.';

  @override
  String get previewNext => 'عرض آخر';

  @override
  String get previewConnect => 'الارتباط بنصفي الآخر';

  @override
  String get previewOnly => 'معاينة فقط · لم يُرسل شيء';

  @override
  String get previewReset => 'إعادة ضبط المعاينة';

  @override
  String get previewExit => 'الخروج من المعاينة';

  @override
  String get previewSettings => 'معاينة';

  @override
  String get previewHelp => 'هذه جولة بلا حساب. كل ما تجربه يبقى على هذا الهاتف.';

  @override
  String get previewContinue => 'متابعة الجولة';

  @override
  String get needsPartnerBody =>
      'هذا الجزء يحتاج إليكما معًا. بعد دعوة نصفك الآخر تصل اللحظات والعناقات من هاتف إلى هاتف.';

  @override
  String get needsAccountTitle => 'البداية الحقيقية؟';

  @override
  String get needsAccountBody => 'إنشاء حساب أو تسجيل الدخول، ثم دعوة نصفك الآخر. لا يُرسل شيء من المعاينة.';

  @override
  String get explore => 'جولة أولًا';

  @override
  String get keepLookTitle => 'الاحتفاظ بشكل المعاينة؟';

  @override
  String get keepLookBody => 'اخترت ألوانًا وغرفة أثناء الجولة. هل نستخدمها لهذا الحساب أيضًا؟';

  @override
  String get keepLookYes => 'الاحتفاظ بها';

  @override
  String get keepLookNo => 'بداية جديدة';

  @override
  String get statusInMeeting => 'في اجتماع';

  @override
  String get statusStudying => 'وقت الدراسة';

  @override
  String get statusFocusing => 'تركيز تام';

  @override
  String get statusOnMyWay => 'في الطريق';

  @override
  String get statusTravelling => 'في سفر';

  @override
  String get statusTakingBreak => 'في استراحة';

  @override
  String get statusNeedHug => 'أحتاج إلى عناق';

  @override
  String get statusThinkingOfYou => 'أفكر فيك';

  @override
  String get statusLoveYou => 'أحبك';

  @override
  String get statusEating => 'وقت الطعام';

  @override
  String get statusWorkingOut => 'وقت الرياضة';

  @override
  String get statusWatching => 'أتابع مسلسلًا';

  @override
  String get statusGaming => 'وقت اللعب';

  @override
  String get statusUnwell => 'لست على ما يرام';

  @override
  String get agoNow => 'الآن';

  @override
  String agoSeconds(int count) {
    return 'قبل $count ث';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count د',
      many: 'قبل $count د',
      few: 'قبل $count د',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
      zero: 'قبل $count د',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count س',
      many: 'قبل $count س',
      few: 'قبل $count س',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
      zero: 'قبل $count س',
    );
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'أمس';

  @override
  String agoSecondsSpoken(int count) {
    return 'قبل $count ثانية';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count دقيقة',
      many: 'قبل $count دقيقة',
      few: 'قبل $count دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
      zero: 'قبل $count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count ساعة',
      many: 'قبل $count ساعة',
      few: 'قبل $count ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
      zero: 'قبل $count ساعة',
    );
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'بقي $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'غدًا $time';
  }

  @override
  String get momentsTitle => 'اللحظات';

  @override
  String get groupTogether => 'معًا';

  @override
  String get groupFocus => 'تركيز';

  @override
  String get groupDaily => 'كل يوم';

  @override
  String get yourMoment => 'لحظتك';

  @override
  String get shareMoment => 'مشاركة لحظة';

  @override
  String get firstMoment => 'مشاركة أول لحظة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get shareMissingYou => 'اشتقت إليك';

  @override
  String get shareFreeForCall => 'مكالمة؟';

  @override
  String get shareSleeping => 'تصبح على خير';

  @override
  String get shareWatching => 'مسلسل';

  @override
  String get shareUnwell => 'متوعك';

  @override
  String get nothingYet => 'لا لحظات بعد';

  @override
  String minutesShort(int count) {
    return '$count د';
  }

  @override
  String hoursShort(int count) {
    return '$count س';
  }

  @override
  String get howLong => 'كم من الوقت؟';

  @override
  String get untilWhen => 'حتى متى؟';

  @override
  String get custom => 'وقت آخر';

  @override
  String get customMinutes => 'دقائق، من 5 إلى 1440';

  @override
  String visibleTo(String time, String name) {
    return 'حتى $time · يراها $name';
  }

  @override
  String get share => 'مشاركة';

  @override
  String addMinutes(int count) {
    return '+$count د';
  }

  @override
  String get changeEnd => 'تغيير وقت الانتهاء';

  @override
  String get endNow => 'إنهاء الآن';

  @override
  String replaceTitle(String moment) {
    return 'استبدال «$moment»؟';
  }

  @override
  String replaceBody(String name, String next) {
    return 'تمكن مشاركة لحظة واحدة في كل مرة. ستظهر «$next» لدى $name بدلًا منها.';
  }

  @override
  String get replaceYes => 'استبدال';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'انتهت اللحظة';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'الآن حتى $time';
  }

  @override
  String get widgetsTitle => 'الأدوات';

  @override
  String widgetsBody(String name) {
    return '$name على شاشتك الرئيسية. تتغير الصورة عند تحديث هاتفك، وقد يستغرق ذلك بعض الوقت.';
  }

  @override
  String get widgetAdd => 'إضافة أداة';

  @override
  String get widgetCustomize => 'تزيين الأداة';

  @override
  String get widgetLater => 'ربما لاحقًا';

  @override
  String get widgetSmall => 'صغيرة';

  @override
  String get widgetWide => 'عريضة';

  @override
  String get widgetSize => 'الحجم';

  @override
  String get widgetColor => 'اللون';

  @override
  String get widgetSignature => 'أصلي';

  @override
  String get widgetMatchApp => 'مثل التطبيق';

  @override
  String get widgetMatchMoment => 'حسب اللحظة';

  @override
  String get widgetOnHome => 'على شاشتك الرئيسية';

  @override
  String get widgetNew => 'أداة جديدة';

  @override
  String get widgetDesign => 'التصميم';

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
  String get widgetApplied => 'تم الحفظ. يعاد رسم الأداة.';

  @override
  String get widgetAsked => 'هاتفك يسأل عن إضافتها.';

  @override
  String get widgetPlaced => 'أصبحت على شاشتك الرئيسية';

  @override
  String get widgetManual =>
      '1. ضغطة طويلة على مكان فارغ في الشاشة الرئيسية.\n2. فتح «الأدوات» والبحث عن Moly.\n3. سحب الأداة إلى المكان المناسب.\nثم اختيار تصميمها هنا.';

  @override
  String get widgetManualIos => 'تظهر أدواتك بالشكل المختار هنا. لتغيير واحدة فقط: ضغطة طويلة عليها ثم Edit Widget.';

  @override
  String get widgetManualTitle => 'إضافة يدوية';

  @override
  String get widgetName => 'إظهار اللقب';

  @override
  String get widgetDays => 'إظهار الذكرى السنوية';

  @override
  String get widgetDaysBody => 'على الأداة العريضة';

  @override
  String get widgetCalm => 'زينة أقل';

  @override
  String get widgetHideBody => 'تعرض كل أداة من Moly قلبًا بدلًا من نصفك الآخر. وتستمر المشاركة كالمعتاد.';

  @override
  String widgetHint(String name) {
    return 'رؤية $name دون فتح Moly.';
  }

  @override
  String get designPinkHeart => 'قلب وردي';

  @override
  String get designMoonlight => 'ضوء القمر';

  @override
  String get designBloom => 'إزهار';

  @override
  String get designPostcard => 'بطاقة بريدية';

  @override
  String get designSimple => 'بسيط';

  @override
  String get designWindowSeat => 'قرب النافذة';

  @override
  String get designLoveLetter => 'رسالة حب';

  @override
  String get designStorybook => 'كتاب حكايات';

  @override
  String get designHeartLocket => 'قلادة قلب';

  @override
  String get designNightGarden => 'حديقة الليل';

  @override
  String get personalizeTitle => 'على ذوقك';

  @override
  String get personalizeBody => 'يتغير هذا الهاتف فقط. شكل الهاتف الآخر يبقى كما هو.';

  @override
  String get personalizeHint => 'ألوان وغرف وبطاقات لهذا الهاتف فقط.';

  @override
  String get personalizeOpen => 'التزيين';

  @override
  String get previewHome => 'الرئيسية';

  @override
  String get previewPostcard => 'بطاقة بريدية';

  @override
  String get previewWidget => 'أداة';

  @override
  String get themes => 'السمات';

  @override
  String get themeBlush => 'وردي';

  @override
  String get themeLavender => 'لافندر';

  @override
  String get themeSage => 'مريمية';

  @override
  String get themeMidnight => 'منتصف الليل';

  @override
  String get themePicnic => 'نزهة الخوخ';

  @override
  String get themeCafe => 'مقهى ماطر';

  @override
  String get themeRose => 'حديقة الورد';

  @override
  String get themeStarglow => 'وهج النجوم';

  @override
  String get themeCherry => 'زهر الكرز';

  @override
  String get themeOcean => 'نسيم البحر';

  @override
  String get themeAutumn => 'رسائل الخريف';

  @override
  String get themeWinter => 'وهج الشتاء';

  @override
  String get frames => 'البطاقات';

  @override
  String get framePaper => 'ورق';

  @override
  String get frameHeart => 'قلوب';

  @override
  String get framePearl => 'لؤلؤ';

  @override
  String get frameRibbon => 'شريط';

  @override
  String get brightness => 'فاتح وداكن';

  @override
  String get brightnessSystem => 'مثل هاتفي';

  @override
  String get brightnessLight => 'فاتح';

  @override
  String get brightnessDark => 'داكن';

  @override
  String get rooms => 'الخلفيات';

  @override
  String get roomTheme => 'غرفة السمة';

  @override
  String get roomDay => 'غرفة مقمرة في المساء';

  @override
  String get roomDayBody => 'من 7 مساءً حتى 6 صباحًا، حسب ساعة هذا الهاتف.';

  @override
  String get accent => 'لون خاص';

  @override
  String get accentNone => 'لون السمة';

  @override
  String get accentUnfit => 'تصعب قراءة هذا اللون هنا. قد يناسب لون أغمق أو أفتح.';

  @override
  String get characters => 'الشخصيات';

  @override
  String get charactersBody => 'شخصيتك الصغيرة. يراها نصفك الآخر.';

  @override
  String get shortcuts => 'الاختصارات';

  @override
  String get shortcutsBody => 'تظهر أولًا في الرئيسية. السحب للترتيب، والتمرير جانبًا للإزالة.';

  @override
  String get shortcutAdd => 'إضافة اختصار';

  @override
  String get shortcutChange => 'تغيير الاختصارات';

  @override
  String get shortcutRemove => 'إزالة';

  @override
  String get shortcutPick => 'اختيار المفضلة';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count من $most أماكن في الرئيسية';
  }

  @override
  String get ownTitle => 'لحظاتك الخاصة';

  @override
  String get ownNew => 'جديد';

  @override
  String get ownPage => 'لحظة من صنعك';

  @override
  String get ownPictures => 'رسومات';

  @override
  String get ownEmoji => 'رموز تعبيرية';

  @override
  String get ownAnyEmoji => 'أي رمز آخر';

  @override
  String get ownHint => 'في المطبخ';

  @override
  String get ownMade => 'يمكن تثبيتها في الرئيسية أو تغيير ترتيبها.';

  @override
  String get ownDeleteBody => 'تختفي أيضًا من الرئيسية.';

  @override
  String get ownEdit => 'تعديل اللحظة';

  @override
  String get usualLength => 'المدة المعتادة';

  @override
  String get favoriteReply => 'الرد المفضل';

  @override
  String get favoriteReplyNone => 'ما يناسب';

  @override
  String get presets => 'أشكالي';

  @override
  String presetsBody(int count, int limit) {
    return '$count من $limit محفوظة';
  }

  @override
  String get presetSave => 'حفظ هذا الشكل';

  @override
  String get presetName => 'الاسم';

  @override
  String get presetRename => 'إعادة التسمية';

  @override
  String get presetDelete => 'حذف';

  @override
  String presetOptions(String name) {
    return 'خيارات $name';
  }

  @override
  String presetLimit(int limit) {
    return 'لديك $limit محفوظة. الخطة الأكبر تتسع للمزيد.';
  }

  @override
  String get presetReadOnly => 'من خطتك السابقة. يمكن استخدامه أو حذفه.';

  @override
  String get presetDeleteBody => 'يُحذف هذا الشكل المحفوظ فقط. يبقى Moly كما هو.';

  @override
  String presetDeleteTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get schedule => 'الجدول';

  @override
  String scheduleBody(int count) {
    return 'ينتقل إلى شكل محفوظ في وقت من اليوم. حتى $count.';
  }

  @override
  String get scheduleActive => 'جدولك يختار الشكل الآن. ما تطبقه هنا يظهر عندما يصبح الجدول فارغًا.';

  @override
  String get scheduleAdd => 'إضافة وقت';

  @override
  String get scheduleNeedsPreset => 'يلزم حفظ شكل أولًا';

  @override
  String get apply => 'تطبيق';

  @override
  String get applied => 'حُفظ على هذا الهاتف';

  @override
  String get reset => 'إعادة الضبط';

  @override
  String get resetTitle => 'إعادة ضبط شكل Moly؟';

  @override
  String get resetBody => 'تعود الألوان والغرفة والبطاقة والاختصارات إلى البداية. وتبقى أشكالك المحفوظة.';

  @override
  String includedIn(String plan) {
    return 'ضمن $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'في هذا الشكل شيء من $plan. يمكنك الاستمرار في رؤيته هنا.';
  }

  @override
  String get seePlans => 'عرض الخطط';

  @override
  String get plans => 'الخطط';

  @override
  String get plansTitle => 'ما يناسبكما معًا';

  @override
  String get plansBody => 'كل ما يجمعكما مجاني لكليكما. الخطط تضيف طرقًا أخرى للتزيين فقط.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'لا شيء للدفع';

  @override
  String get planFreeBody => 'كل اللحظات والمؤقتات والردود والارتباط والخصوصية. والأداتان المصورتان.';

  @override
  String get planMonthly => 'شهري';

  @override
  String get planYearly => 'سنوي';

  @override
  String planInstead(String price, String before) {
    return '$price بدلًا من $before لاثني عشر شهرًا منفردًا';
  }

  @override
  String planSave(int percent) {
    return 'توفير $percent%';
  }

  @override
  String get planOnce => 'دفعة واحدة للأبد';

  @override
  String planOncePrice(String price) {
    return '$price مرة واحدة';
  }

  @override
  String planPerMonth(String price) {
    return '$price في الشهر';
  }

  @override
  String planPerYear(String price) {
    return '$price في السنة';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets تصاميم أدوات، $themes سمات، $rooms غرف';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits ملابس مناسبة، ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(presets, locale: localeName, other: '$presets أشكال محفوظة');
    return '$frames بطاقات، $_temp0$_temp1';
  }

  @override
  String get planCustom => 'لون خاص وجدول لأشكالك';

  @override
  String get planLifetime => 'كل ما في Pro، للأبد';

  @override
  String get planCovers => 'لكليكما';

  @override
  String planAll(String plan) {
    return 'كل ما في $plan';
  }

  @override
  String planMoreThemes(int count) {
    return '$count سمات إضافية، لكل منها غرفتها';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames بطاقات إضافية و$outfits ملابس منقوشة';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count تصاميم أدوات إضافية';
  }

  @override
  String planMorePresets(int count) {
    return 'حتى $count أشكال محفوظة';
  }

  @override
  String get planNoSubscription => 'دفعة واحدة بلا اشتراك';

  @override
  String get planWidgets => 'تصاميم الأدوات';

  @override
  String get planCompare => 'مقارنة';

  @override
  String get planCompareNote => 'في Lifetime كل ما في Pro.';

  @override
  String get planRowMonth => 'السعر في الشهر';

  @override
  String get planRowYear => 'السعر في السنة';

  @override
  String get planRowMoments => 'اللحظات والردود والارتباط';

  @override
  String get planRowWidgets => 'تصاميم الأدوات';

  @override
  String get planRowThemes => 'السمات والغرف';

  @override
  String get planRowFrames => 'البطاقات';

  @override
  String get planRowPresets => 'الأشكال المحفوظة';

  @override
  String get planHas => 'نعم';

  @override
  String get planHasNot => 'لا';

  @override
  String get planOffShort => 'غير معروض للبيع بعد. قد تتغير الأسعار.';

  @override
  String get planOpenPersonalize => 'تجربته في «التزيين»';

  @override
  String get planCurrent => 'خطتك';

  @override
  String get planThroughPartner => 'مشمولة عن طريق نصفك الآخر';

  @override
  String get planPending => 'عملية الشراء في انتظار المتجر.';

  @override
  String get planGrace => 'لم يتمكن المتجر من التجديد. تستمر خطتك أثناء إعادة المحاولة.';

  @override
  String planCanceled(String date) {
    return 'لن تتجدد. لك حتى $date.';
  }

  @override
  String planUntil(String date) {
    return 'تتجدد في $date.';
  }

  @override
  String get planEnded => 'انتهت خطتك. اختياراتك محفوظة وتعود عند التجديد.';

  @override
  String planBuy(String plan) {
    return 'الحصول على $plan';
  }

  @override
  String get planKeepFree => 'البقاء على Free';

  @override
  String get planOff => 'غير معروض للبيع بعد. يمكن تجربة كل الأشكال الآن في «التزيين».';

  @override
  String get planTest => 'متجر تجريبي. لا نقود حقيقية.';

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
  String get planRestore => 'استعادة المشتريات';

  @override
  String get planRestored => 'مشترياتك محدثة';

  @override
  String get planNothing => 'لا توجد مشتريات لهذا الحساب';

  @override
  String get planTerms =>
      'تتجدد الاشتراكات حتى إلغائها في متجرك، قبل موعد الدفع التالي بيوم على الأقل. الشراء لك. ونصفك الآخر مشمول ما دمتما مرتبطين.';

  @override
  String get planLifetimeNote => 'لديك اشتراك؟ شراء Lifetime لا يلغيه. يُرجى إنهاؤه في متجرك.';

  @override
  String get planLifetimeRunning => 'لديك اشتراك جارٍ. Lifetime لا يلغيه، لذا يُرجى إنهاؤه في متجرك أيضًا.';

  @override
  String get planNeedsAccount => 'يلزم تسجيل الدخول أولًا لتكون الخطة لك';

  @override
  String get planTestTitle => 'شراء تجريبي';

  @override
  String planTestBody(String plan) {
    return 'هذا خادم تجريبي. يتم تفعيل $plan دون دفع.';
  }

  @override
  String get planPrivacy => 'نحتفظ بمرجع للشراء وتاريخ انتهائه، ولا نحتفظ ببيانات الدفع.';

  @override
  String get settingsAppearance => 'الشكل والأدوات';

  @override
  String get settingsAccessibility =>
      'حجم النص والتباين والحركة حسب إعدادات هاتفك. ألوان Moly واضحة للقراءة في كل سمة.';

  @override
  String get settingsLicences => 'التراخيص';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get legalTerms => 'شروط الاستخدام';

  @override
  String get legalPrivacy => 'سياسة الخصوصية';

  @override
  String legalVersion(String date) {
    return 'إصدار $date';
  }

  @override
  String get legalKeep => 'حفظ نسخة أو مشاركتها';

  @override
  String get legalDraft => 'هذه مسودة. ما زالت البيانات بين القوسين المزدوجين ناقصة.';

  @override
  String agreeTerms(int age, String terms) {
    return 'عمري $age سنة على الأقل وأوافق على $terms.';
  }

  @override
  String get agreeMissing => 'يلزم وضع علامة في المربع للمتابعة';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get language => 'اللغة';

  @override
  String get legalEnglish => 'هذا النص متوفر بالإنجليزية فقط.';

  @override
  String get guide => 'كيف يعمل Moly';

  @override
  String get guideSkip => 'تخطٍّ';

  @override
  String get guideNext => 'التالي';

  @override
  String get guideHow => 'عرض الطريقة';

  @override
  String get guideOpen => 'فتح الأدوات';

  @override
  String get guideShareBody => 'لمسة واحدة تخبر نصفك الآخر بحالك.';

  @override
  String get guideLove => 'إرسال بعض الحب';

  @override
  String get guideLoveBody => 'عناق أو قبلة أو مجرد تحية.';

  @override
  String get guideHold => 'ضغطة طويلة';

  @override
  String get guideHoldBody => 'على مكان فارغ في شاشتك الرئيسية.';

  @override
  String get guideEdit => 'لمس الفرشاة';

  @override
  String get guideEditBody => 'في بعض أجهزة iPhone مكتوب Edit.';

  @override
  String get guideMenu => 'اختيار Add Widget';

  @override
  String get guideMenuBody => 'هو الخيار الأول.';

  @override
  String get guideFind => 'البحث عن Moly';

  @override
  String get guideFindBody => 'كتابة الاسم ثم لمسه.';

  @override
  String get guideSize => 'اختيار الحجم';

  @override
  String get guideSizeBody => 'تمرير، ثم لمس Add Widget.';

  @override
  String get guideAdd => 'لمس «إضافة أداة»';

  @override
  String get guideAddBody => 'في Moly، في صفحة الأدوات.';

  @override
  String get guideAsk => 'إضافة إلى الشاشة';

  @override
  String get guideAskBody => 'يسأل هاتفك مرة واحدة. هذا كل شيء.';

  @override
  String get errorPlan => 'هذا ليس ضمن خطتك.';

  @override
  String get togetherFor => 'معًا منذ';

  @override
  String get togetherSinceToday => 'معًا منذ اليوم';

  @override
  String get today => 'اليوم';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومين',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتين',
      one: 'سنة واحدة',
      zero: '$count سنة',
    );
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days يوم';
  }

  @override
  String yearsShort(int years) {
    return '$years سنة';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years سنة $days يوم';
  }

  @override
  String get anniversaryAdd => 'إضافة الذكرى السنوية';

  @override
  String get anniversaryChange => 'تغيير اليوم';

  @override
  String get anniversaryToday => 'ذكرى سنوية سعيدة';

  @override
  String get anniversaryTitle => 'متى التقيتما؟';

  @override
  String anniversarySaved(String name) {
    return 'حُفظ لك ولـ $name';
  }

  @override
  String get anniversaryRemoved => 'أُزيلت الذكرى السنوية';

  @override
  String get remove => 'إزالة';

  @override
  String get save => 'حفظ';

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
  String get errorLimit => 'أقصى مدة للحظة 24 ساعة.';

  @override
  String get errorEnd => 'لقد مر ذلك الوقت.';

  @override
  String get errorBillingOff => 'الشراء غير مفعّل بعد.';

  @override
  String get errorPurchase => 'تعذر تأكيد عملية الشراء. لم يتغير شيء.';

  @override
  String get widgetDescription => 'شخصية نصفك الآخر واللحظة التي شاركها. تتغير عند تحديث هاتفك.';

  @override
  String get widgetOpen => 'فتح Moly';

  @override
  String get hugSent => 'أُرسل العناق';

  @override
  String get hiSent => 'أُرسلت التحية';

  @override
  String sharedAt(String time) {
    return 'تمت المشاركة $time';
  }

  @override
  String togetherDays(int days) {
    return 'معًا منذ $days يوم';
  }

  @override
  String togetherYears(int years) {
    return 'معًا منذ $years سنة';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return 'معًا منذ $years سنة و$days يوم';
  }

  @override
  String get agoAfter => '';

  @override
  String get widgetAsChosen => 'كما في Moly';

  @override
  String get widgetLook => 'الشكل';

  @override
  String get widgetLookBody => 'اختيار تصميم وألوان لهذه الأداة.';
}
