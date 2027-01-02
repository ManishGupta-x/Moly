// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class StringsTr extends Strings {
  StringsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Küçük sevgi anları.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get back => 'Geri';

  @override
  String get done => 'Tamam';

  @override
  String get settings => 'Ayarlar';

  @override
  String get signUpTitle => 'Moly’ye katıl';

  @override
  String get signInTitle => 'Tekrar hoş geldin';

  @override
  String get emailLabel => 'E-posta adresi';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Sana 6 haneli bir kod göndereceğiz.';

  @override
  String get emailHelpMore => 'Şifre gerekmez.';

  @override
  String get clear => 'Temizle';

  @override
  String get emailInvalid => 'Bu bir e-posta adresine benzemiyor.';

  @override
  String get sendCode => 'Kod gönder';

  @override
  String get codeTitle => 'E-postana bak';

  @override
  String get codeHelp => '6 haneli kodu gir. Gönderildiği adres:';

  @override
  String get codeMissing => 'Kod gelmedi mi?';

  @override
  String get codeResend => 'Kodu tekrar gönder';

  @override
  String get codeChangeEmail => 'E-postayı değiştir';

  @override
  String get nameTitle => 'Adın ne?';

  @override
  String get nameHelp => 'Sevgilinin Moly’de\ngöreceği adı seç.';

  @override
  String get nameLabel => 'Ad ya da takma ad';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Sonra değiştirebilirsin.';

  @override
  String get nameSubmit => 'Hesap oluştur';

  @override
  String stepOf(int step, int count) {
    return '$step / $count';
  }

  @override
  String get codeLabel => 'Doğrulama kodu';

  @override
  String get codeSubmit => 'E-postayı doğrula';

  @override
  String get codeAgain => 'Yeni kod gönder';

  @override
  String get codeResent => 'Yeni kod yolda';

  @override
  String get characterTitle => 'Minik sen';

  @override
  String get characterHint => 'Onun telefonunda böyle görüneceksin.';

  @override
  String get nicknameLabel => 'Takma ad';

  @override
  String get nicknameMissing => 'Sevgilin sana ne diyor?';

  @override
  String get optionBase => 'Karakter';

  @override
  String get optionSkin => 'Ten';

  @override
  String get optionHairColor => 'Saç';

  @override
  String get optionOutfitColor => 'Kıyafet';

  @override
  String get outfitSets => 'Desenli kıyafetler';

  @override
  String get outfitSetsBody => 'Temalara uyar. Sevgilin ne giydiğini görür.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number / $count';
  }

  @override
  String get characterSave => 'İşte ben';

  @override
  String get pairTitle => 'Birbirinizi bulun';

  @override
  String get pairBody => 'Moly yalnızca ikiniz için. Eşleşmek için ikinizin de evet demesi gerekir.';

  @override
  String get pairCreate => 'Davet oluştur';

  @override
  String get pairHaveCode => 'Kodum var';

  @override
  String get pairCodeLabel => 'Davet kodu';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Katıl';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'Son eşleşme bu telefonda bitti. İnternet gelene kadar Moly’yi açık tut ki ikiniz için de bitsin.';

  @override
  String get needsPartnerTitle => 'Önce bir sevgili gerek';

  @override
  String get inviteTitle => 'Sevgilini davet et';

  @override
  String get inviteBody => 'Bu kodu paylaş. Bir kez ve 15 dakika çalışır.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Davet kodu $code';
  }

  @override
  String get inviteShare => 'Kodu paylaş';

  @override
  String inviteShareText(String code) {
    return 'Ana ekranın için minik bir ben yaptım. Moly’de eşleşelim mi? Kodum $code';
  }

  @override
  String get inviteWaiting => 'Kodun girilmesi bekleniyor…';

  @override
  String get inviteCancel => 'Daveti iptal et';

  @override
  String get inviteClosedTitle => 'Bu davet kapandı';

  @override
  String get inviteClosedBody => 'Kullanıldı, iptal edildi ya da süresi doldu. Hiçbir şey paylaşılmadı.';

  @override
  String get inviteFresh => 'Baştan başla';

  @override
  String confirmTitle(String name) {
    return '$name ile eşleş?';
  }

  @override
  String get confirmBody =>
      'Karakterlerinizi, anlarınızı, yanıtlarınızı ve gönderme saatlerini paylaşacaksınız. Telefona bakan herkes widget’ı görebilir.';

  @override
  String get confirmNoLocation => 'Konum yok, son görülme yok';

  @override
  String get confirmAnytime => 'İstediğin zaman ayrıl';

  @override
  String get confirmYes => 'Eşleşmeyi onayla';

  @override
  String get confirmNo => 'Reddet';

  @override
  String confirmWaiting(String name) {
    return 'Evet dedin. $name bekleniyor…';
  }

  @override
  String get you => 'Sen';

  @override
  String get togetherTitle => 'Artık ikiniz birliktesiniz!';

  @override
  String get togetherBody => 'Pencere kenarındaki bu köşe artık sizin.';

  @override
  String get togetherHello => 'İlk merhabayı gönder';

  @override
  String get statusAwake => 'Uyanığım';

  @override
  String get statusSleeping => 'Uyku vakti';

  @override
  String get statusBusy => 'Şu an meşgulüm';

  @override
  String get statusMissingYou => 'Seni özledim';

  @override
  String get statusFreeForCall => 'Aramaya müsaitim';

  @override
  String get statusUnknown => 'Bir an paylaşıldı';

  @override
  String get statusNone => 'Paylaşılan an yok';

  @override
  String get sayAwake => 'Uyandım!';

  @override
  String get saySleeping => 'İyi geceler';

  @override
  String get sayBusy => 'Şu an meşgulüm';

  @override
  String get sayMissingYou => 'Seni özledim';

  @override
  String get sayFreeForCall => 'Arayayım mı?';

  @override
  String get sayOnMyWay => 'Yoldayım!';

  @override
  String get sayTravelling => 'Seyahatteyim';

  @override
  String get sayNeedHug => 'Sarılır mısın?';

  @override
  String get sayLoveYou => 'Seni seviyorum';

  @override
  String get sayEating => 'Yemekteyim';

  @override
  String get sayNone => 'Henüz an yok';

  @override
  String get sayHug => 'Sana sarılıyorum!';

  @override
  String get sayHi => 'Selam!';

  @override
  String get sayKiss => 'Sana bir öpücük!';

  @override
  String get sayMissYouToo => 'Ben de özledim!';

  @override
  String get sayFreeNow => 'Şimdi müsaitim!';

  @override
  String get gestureMissYouToo => 'Ben de özledim';

  @override
  String get gestureHug => 'Sarıl';

  @override
  String get gestureHi => 'Selam';

  @override
  String get gestureKiss => 'Öpücük';

  @override
  String get gestureFreeNow => 'Müsaitim';

  @override
  String get gestureBusyNow => 'Meşgulüm';

  @override
  String get sendMissYouToo => 'Ben de özledim';

  @override
  String get sendHug => 'Sarıl';

  @override
  String get sendHi => 'Selam ver';

  @override
  String get sendKiss => 'Öpücük gönder';

  @override
  String get sendFreeNow => 'Şimdi müsaitim';

  @override
  String get sendBusyNow => 'Şu an meşgulüm';

  @override
  String receivedMissYouToo(String name) {
    return '$name de seni özledi';
  }

  @override
  String receivedHi(String name) {
    return '$name selam söylüyor';
  }

  @override
  String receivedHug(String name) {
    return '$name sana sarıldı';
  }

  @override
  String receivedKiss(String name) {
    return '$name sana öpücük gönderdi';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name şimdi müsait';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name şu an meşgul';
  }

  @override
  String receivedUnknown(String name) {
    return '$name seni düşünüyor';
  }

  @override
  String until(String time) {
    return '$time saatine kadar';
  }

  @override
  String lastUpdated(String time) {
    return 'Çevrimdışı · son güncelleme $time';
  }

  @override
  String sendLove(String name) {
    return '$name için biraz sevgi';
  }

  @override
  String fromPartner(String name) {
    return '$name gönderdi';
  }

  @override
  String sentTo(String name) {
    return '$name kişisine gönderildi';
  }

  @override
  String get editCharacter => 'Karakterimi düzenle';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count saat', one: '1 saat');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count dk';
  }

  @override
  String get pausedBanner => 'Paylaşım duraklatıldı. Ayarlar’dan sürdür.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Bu telefonda gizle';

  @override
  String get settingsPrivacy => 'Paylaşım';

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
  String get settingsPause => 'Paylaşımı duraklat';

  @override
  String get settingsPauseBody =>
      'Şu an paylaştığını geri alır ve yeni anları durdurur. Sevgilin yalnızca karakterini görür.';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String disconnect(String name) {
    return '$name ile bağı kes';
  }

  @override
  String disconnectTitle(String name) {
    return '$name ile bağı kes?';
  }

  @override
  String get disconnectBody =>
      'Paylaşım ikiniz için de durur ve paylaşılan anlar silinir. Diğer telefon yenilenene kadar son resmi gösterebilir. Yeniden eşleşmek için ikinizin de tekrar evet demesi gerekir.';

  @override
  String get disconnectYes => 'Bağı kes';

  @override
  String get logOut => 'Çıkış yap';

  @override
  String get deleteAccount => 'Hesabımı sil';

  @override
  String get deleteTitle => 'Hesabın silinsin mi?';

  @override
  String get deleteBody =>
      'Eşleşmeniz ikiniz için de hemen biter ve her yerden çıkış yapılır. 7 gün sonra e-posta adresin, karakterin ve diğer her şey silinir.\n\nVazgeçtin mi? O zamana kadar giriş yap, hesabın kalır. Yeniden eşleşmeniz gerekir.';

  @override
  String get deleteSendCode => 'Bana kod gönder';

  @override
  String get deleteCodeSent => 'E-postana bir kod gönderdik. Hesabını silmek için gir.';

  @override
  String get deleteDone => 'Hesabın 7 gün içinde silinecek. Kalması için önce giriş yap.';

  @override
  String get deleteCancelled => 'Tekrar hoş geldin! Hesabın kalıyor.';

  @override
  String get errorOffline => 'İnternet yok gibi. Birazdan tekrar dene.';

  @override
  String get errorNotSent => 'Paylaşılamadı. Hiçbir şey gönderilmedi, tekrar dene.';

  @override
  String get errorCode => 'Kod yanlış ya da süresi dolmuş.';

  @override
  String get errorTooMany => 'Çok fazla deneme oldu. Birkaç dakika bekle.';

  @override
  String get errorSlow => 'Normalden uzun sürüyor, e-postana bak';

  @override
  String get errorMail => 'E-posta gönderilemedi. Birazdan tekrar dene.';

  @override
  String get errorInviteClosed => 'Bu kod artık çalışmıyor. Yenisini iste.';

  @override
  String get errorOwnInvite => 'Bu senin kendi kodun. Sevgiline gönder.';

  @override
  String get errorAlreadyPaired => 'İkinizden biri zaten başkasıyla eşleşmiş.';

  @override
  String get errorPaused => 'Paylaşım duraklatıldı. Önce Ayarlar’dan sürdür.';

  @override
  String get errorMomentPassed => 'O an çoktan geçti.';

  @override
  String get errorStatusChanged => 'Anın başka bir telefonda değişti. Bak ve tekrar dene.';

  @override
  String get errorOther => 'Bir şeyler ters gitti. Tekrar dene.';

  @override
  String get welcomeTitle => 'Biraz daha yakın,\nuzakta bile.';

  @override
  String get welcomeBody => 'Sessiz bir “seni özledim”i doğrudan sevgilinin ana ekranına gönder.';

  @override
  String get welcomeGuest => 'Misafir olarak bak';

  @override
  String get welcomeStart => 'Hesap oluştur';

  @override
  String get welcomeHaveAccount => 'Hesabın var mı?';

  @override
  String get welcomeSignIn => 'Giriş yap';

  @override
  String get tabHome => 'Ana sayfa';

  @override
  String get tabWidgets => 'Widget’lar';

  @override
  String get tabPersonalize => 'Süsle';

  @override
  String previewPartner(String name) {
    return '$name, bu önizlemedeki sevgilin';
  }

  @override
  String previewWith(String name) {
    return '$name ile önizleme';
  }

  @override
  String get previewNote => 'Hiçbir şey gönderilmez.';

  @override
  String get previewNext => 'Başka göster';

  @override
  String get previewConnect => 'Sevgilimle bağlan';

  @override
  String get previewOnly => 'Yalnızca önizleme · Gönderilmedi';

  @override
  String get previewReset => 'Önizlemeyi sıfırla';

  @override
  String get previewExit => 'Önizlemeden çık';

  @override
  String get previewSettings => 'Önizleme';

  @override
  String get previewHelp => 'Hesapsız geziyorsun. Denediğin her şey bu telefonda kalır.';

  @override
  String get previewContinue => 'Gezmeye devam et';

  @override
  String get needsPartnerBody =>
      'Bunun için ikiniz de gereksiniz. Sevgilini davet et, anlarınız ve sarılmalarınız telefondan telefona ulaşsın.';

  @override
  String get needsAccountTitle => 'Gerçeğine hazır mısın?';

  @override
  String get needsAccountBody =>
      'Hesap oluştur ya da giriş yap, sonra sevgilini davet et. Önizlemeden hiçbir şey gönderilmez.';

  @override
  String get explore => 'Önce göz at';

  @override
  String get keepLookTitle => 'Önizleme görünümü kalsın mı?';

  @override
  String get keepLookBody => 'Gezerken renkler ve bir oda seçtin. Bu hesap için de kullanılsın mı?';

  @override
  String get keepLookYes => 'Kalsın';

  @override
  String get keepLookNo => 'Sıfırdan başla';

  @override
  String get statusInMeeting => 'Toplantıda';

  @override
  String get statusStudying => 'Ders zamanı';

  @override
  String get statusFocusing => 'Tam odak';

  @override
  String get statusOnMyWay => 'Yolda';

  @override
  String get statusTravelling => 'Seyahatte';

  @override
  String get statusTakingBreak => 'Molada';

  @override
  String get statusNeedHug => 'Sarılır mısın?';

  @override
  String get statusThinkingOfYou => 'Aklımdasın';

  @override
  String get statusLoveYou => 'Seni seviyorum';

  @override
  String get statusEating => 'Yemekte';

  @override
  String get statusWorkingOut => 'Sporda';

  @override
  String get statusWatching => 'Dizi başında';

  @override
  String get statusGaming => 'Oyunda';

  @override
  String get statusUnwell => 'Pek iyi değilim';

  @override
  String get agoNow => 'Az önce';

  @override
  String agoSeconds(int count) {
    return '$count sn önce';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dk önce', one: '1 dk önce');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sa önce', one: '1 sa önce');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Dün';

  @override
  String agoSecondsSpoken(int count) {
    return '$count saniye önce';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dakika önce', one: '1 dakika önce');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count saat önce', one: '1 saat önce');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return '$time kaldı';
  }

  @override
  String tomorrowAt(String time) {
    return 'yarın $time';
  }

  @override
  String get momentsTitle => 'Anlar';

  @override
  String get groupTogether => 'Birlikte';

  @override
  String get groupFocus => 'Odak';

  @override
  String get groupDaily => 'Her gün';

  @override
  String get yourMoment => 'Senin anın';

  @override
  String get shareMoment => 'Bir an paylaş';

  @override
  String get firstMoment => 'İlk anını paylaş';

  @override
  String get seeAll => 'Tümünü gör';

  @override
  String get shareMissingYou => 'Özledim';

  @override
  String get shareFreeForCall => 'Arayayım mı?';

  @override
  String get shareSleeping => 'İyi geceler';

  @override
  String get shareWatching => 'Dizi';

  @override
  String get shareUnwell => 'Hasta';

  @override
  String get nothingYet => 'Henüz an yok';

  @override
  String minutesShort(int count) {
    return '$count dk';
  }

  @override
  String hoursShort(int count) {
    return '$count sa';
  }

  @override
  String get howLong => 'Ne kadar?';

  @override
  String get untilWhen => 'Saat kaça kadar?';

  @override
  String get custom => 'Özel';

  @override
  String get customMinutes => 'Dakika, 5 ile 1440 arası';

  @override
  String visibleTo(String time, String name) {
    return '$time saatine kadar · $name görür';
  }

  @override
  String get share => 'Paylaş';

  @override
  String addMinutes(int count) {
    return '+$count dk';
  }

  @override
  String get changeEnd => 'Bitiş saatini değiştir';

  @override
  String get endNow => 'Şimdi bitir';

  @override
  String replaceTitle(String moment) {
    return '“$moment” değişsin mi?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Aynı anda tek an paylaşılır. $name bunun yerine “$next” görecek.';
  }

  @override
  String get replaceYes => 'Değiştir';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'An bitti';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Artık $time saatine kadar';
  }

  @override
  String get widgetsTitle => 'Widget’lar';

  @override
  String widgetsBody(String name) {
    return '$name ana ekranında. Resim, telefonun yenilenince değişir; bu biraz sürebilir.';
  }

  @override
  String get widgetAdd => 'Widget ekle';

  @override
  String get widgetCustomize => 'Widget’ı süsle';

  @override
  String get widgetLater => 'Belki sonra';

  @override
  String get widgetSmall => 'Küçük';

  @override
  String get widgetWide => 'Geniş';

  @override
  String get widgetSize => 'Boyut';

  @override
  String get widgetColor => 'Renk';

  @override
  String get widgetSignature => 'Özgün';

  @override
  String get widgetMatchApp => 'Uygulama gibi';

  @override
  String get widgetMatchMoment => 'Ana uygun';

  @override
  String get widgetOnHome => 'Ana ekranında';

  @override
  String get widgetNew => 'Yeni widget';

  @override
  String get widgetDesign => 'Tasarım';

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
  String get widgetApplied => 'Kaydedildi. Widget’ın yeniden çiziliyor.';

  @override
  String get widgetAsked => 'Telefonun eklensin mi diye soruyor.';

  @override
  String get widgetPlaced => 'Artık ana ekranında';

  @override
  String get widgetManual =>
      '1. Ana ekranda boş bir yere basılı tut.\n2. Widget’lar’a dokun ve Moly’yi ara.\n3. Bir widget’ı istediğin yere sürükle.\nSonra tasarımını burada seç.';

  @override
  String get widgetManualIos =>
      'Widget’ların burada seçtiğin görünümü taşır. Yalnızca birini değiştirmek için basılı tut ve Edit Widget’a dokun.';

  @override
  String get widgetManualTitle => 'Kendin ekle';

  @override
  String get widgetName => 'Takma adı göster';

  @override
  String get widgetDays => 'Yıl dönümünü göster';

  @override
  String get widgetDaysBody => 'Geniş widget’ta';

  @override
  String get widgetCalm => 'Daha az süs';

  @override
  String get widgetHideBody =>
      'Her Moly widget’ı sevgilinin yerine bir kalp gösterir. Paylaşmaya her zamanki gibi devam edersin.';

  @override
  String widgetHint(String name) {
    return 'Moly’yi açmadan $name burada.';
  }

  @override
  String get designPinkHeart => 'Pembe kalp';

  @override
  String get designMoonlight => 'Ay ışığı';

  @override
  String get designBloom => 'Çiçek';

  @override
  String get designPostcard => 'Kartpostal';

  @override
  String get designSimple => 'Sade';

  @override
  String get designWindowSeat => 'Pencere kenarı';

  @override
  String get designLoveLetter => 'Aşk mektubu';

  @override
  String get designStorybook => 'Masal kitabı';

  @override
  String get designHeartLocket => 'Madalyon';

  @override
  String get designNightGarden => 'Gece bahçesi';

  @override
  String get personalizeTitle => 'Kendine göre yap';

  @override
  String get personalizeBody => 'Yalnızca bu telefon değişir. Sevgilinin görünümü aynı kalır.';

  @override
  String get personalizeHint => 'Renkler, odalar ve kartpostallar, yalnızca bu telefon için.';

  @override
  String get personalizeOpen => 'Süsle';

  @override
  String get previewHome => 'Ana sayfa';

  @override
  String get previewPostcard => 'Kartpostal';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Temalar';

  @override
  String get themeBlush => 'Pembe';

  @override
  String get themeLavender => 'Lavanta';

  @override
  String get themeSage => 'Adaçayı';

  @override
  String get themeMidnight => 'Gece yarısı';

  @override
  String get themePicnic => 'Şeftali pikniği';

  @override
  String get themeCafe => 'Yağmurlu kafe';

  @override
  String get themeRose => 'Gül bahçesi';

  @override
  String get themeStarglow => 'Yıldız ışığı';

  @override
  String get themeCherry => 'Kiraz çiçeği';

  @override
  String get themeOcean => 'Deniz esintisi';

  @override
  String get themeAutumn => 'Güz mektupları';

  @override
  String get themeWinter => 'Kış ışığı';

  @override
  String get frames => 'Kartpostallar';

  @override
  String get framePaper => 'Kâğıt';

  @override
  String get frameHeart => 'Kalpler';

  @override
  String get framePearl => 'İnci';

  @override
  String get frameRibbon => 'Kurdele';

  @override
  String get brightness => 'Açık ve koyu';

  @override
  String get brightnessSystem => 'Telefonum gibi';

  @override
  String get brightnessLight => 'Açık';

  @override
  String get brightnessDark => 'Koyu';

  @override
  String get rooms => 'Arka planlar';

  @override
  String get roomTheme => 'Temanın odası';

  @override
  String get roomDay => 'Akşamları ay ışıklı oda';

  @override
  String get roomDayBody => 'Bu telefonun saatine göre 19.00’dan 06.00’ya kadar.';

  @override
  String get accent => 'Özel renk';

  @override
  String get accentNone => 'Temanın rengi';

  @override
  String get accentUnfit => 'Bu renk burada zor okunur. Daha koyu ya da açık bir renk dene.';

  @override
  String get characters => 'Karakterler';

  @override
  String get charactersBody => 'Minik halin. Sevgilin görür.';

  @override
  String get shortcuts => 'Kısayollar';

  @override
  String get shortcutsBody => 'Ana sayfada en önde durur. Sıralamak için sürükle, kaldırmak için sola kaydır.';

  @override
  String get shortcutAdd => 'Kısayol ekle';

  @override
  String get shortcutChange => 'Kısayolları değiştir';

  @override
  String get shortcutRemove => 'Kaldır';

  @override
  String get shortcutPick => 'Favorilerini seç';

  @override
  String shortcutPickBody(int count, int most) {
    return 'Ana sayfada $most yerden $count';
  }

  @override
  String get ownTitle => 'Seninkiler';

  @override
  String get ownNew => 'Yeni';

  @override
  String get ownPage => 'Sana özel an';

  @override
  String get ownPictures => 'Resimler';

  @override
  String get ownEmoji => 'Emoji';

  @override
  String get ownAnyEmoji => 'Başka bir emoji';

  @override
  String get ownHint => 'Mutfakta';

  @override
  String get ownMade => 'Ana sayfaya sabitle ya da sırasını değiştir.';

  @override
  String get ownDeleteBody => 'Ana sayfandan da kalkar.';

  @override
  String get ownEdit => 'Anı düzenle';

  @override
  String get usualLength => 'Her zamanki süre';

  @override
  String get favoriteReply => 'Favori yanıt';

  @override
  String get favoriteReplyNone => 'Hangisi uyarsa';

  @override
  String get presets => 'Görünümlerim';

  @override
  String presetsBody(int count, int limit) {
    return '$limit yerden $count dolu';
  }

  @override
  String get presetSave => 'Bu görünümü kaydet';

  @override
  String get presetName => 'Ad';

  @override
  String get presetRename => 'Yeniden adlandır';

  @override
  String get presetDelete => 'Sil';

  @override
  String presetOptions(String name) {
    return '$name seçenekleri';
  }

  @override
  String presetLimit(int limit) {
    return '$limit kayıtlı görünümün var. Daha büyük bir planda daha çok yer var.';
  }

  @override
  String get presetReadOnly => 'Önceki planından kaldı. Kullanabilir ya da silebilirsin.';

  @override
  String get presetDeleteBody => 'Yalnızca bu kayıtlı görünüm gider. Moly şimdiki gibi kalır.';

  @override
  String presetDeleteTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get schedule => 'Zaman çizelgesi';

  @override
  String scheduleBody(int count) {
    return 'Günün bir saatinde kayıtlı bir görünüme geçer. En çok $count.';
  }

  @override
  String get scheduleActive => 'Şu an görünümü çizelgen seçiyor. Burada uyguladığın, çizelge boşalınca görünür.';

  @override
  String get scheduleAdd => 'Saat ekle';

  @override
  String get scheduleNeedsPreset => 'Önce bir görünüm kaydet';

  @override
  String get apply => 'Uygula';

  @override
  String get applied => 'Bu telefona kaydedildi';

  @override
  String get reset => 'Sıfırla';

  @override
  String get resetTitle => 'Moly’nin görünümü sıfırlansın mı?';

  @override
  String get resetBody => 'Renkler, oda, kartpostal ve kısayollar başa döner. Kayıtlı görünümlerin kalır.';

  @override
  String includedIn(String plan) {
    return '$plan planında';
  }

  @override
  String lockedApply(String plan) {
    return 'Bu görünümde $plan planından bir şey var. Burada bakmaya devam edebilirsin.';
  }

  @override
  String get seePlans => 'Planları gör';

  @override
  String get plans => 'Planlar';

  @override
  String get plansTitle => 'İkinize uyanı seçin';

  @override
  String get plansBody =>
      'Sizi bağlayan her şey ikiniz için de ücretsiz. Planlar yalnızca daha çok süsleme yolu ekler.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Ödeme yok';

  @override
  String get planFreeBody => 'Tüm anlar, zamanlayıcılar, yanıtlar, eşleşme ve gizlilik. İki resimli widget da.';

  @override
  String get planMonthly => 'Aylık';

  @override
  String get planYearly => 'Yıllık';

  @override
  String planInstead(String price, String before) {
    return 'On iki tek ay için $before yerine $price';
  }

  @override
  String planSave(int percent) {
    return '%$percent tasarruf';
  }

  @override
  String get planOnce => 'Bir kez öde, senin olsun';

  @override
  String planOncePrice(String price) {
    return 'Bir kez $price';
  }

  @override
  String planPerMonth(String price) {
    return 'Ayda $price';
  }

  @override
  String planPerYear(String price) {
    return 'Yılda $price';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets widget tasarımı, $themes tema, $rooms oda';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits uyumlu kıyafet, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(presets, locale: localeName, other: '$presets kayıtlı görünüm');
    return '$frames kartpostal, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Özel renk ve görünümlerin için zaman çizelgesi';

  @override
  String get planLifetime => 'Pro’daki her şey, hep senin';

  @override
  String get planCovers => 'İkinizi de kapsar';

  @override
  String planAll(String plan) {
    return '$plan planındaki her şey';
  }

  @override
  String planMoreThemes(int count) {
    return '$count tema daha, her birinin kendi odası var';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames kartpostal ve $outfits desenli kıyafet daha';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count widget tasarımı daha';
  }

  @override
  String planMorePresets(int count) {
    return '$count kayıtlı görünüme kadar';
  }

  @override
  String get planNoSubscription => 'Tek ödeme, abonelik yok';

  @override
  String get planWidgets => 'Widget tasarımları';

  @override
  String get planCompare => 'Yan yana';

  @override
  String get planCompareNote => 'Lifetime, Pro’daki her şeyi içerir.';

  @override
  String get planRowMonth => 'Aylık fiyat';

  @override
  String get planRowYear => 'Yıllık fiyat';

  @override
  String get planRowMoments => 'Anlar, yanıtlar ve eşleşme';

  @override
  String get planRowWidgets => 'Widget tasarımları';

  @override
  String get planRowThemes => 'Temalar ve odalar';

  @override
  String get planRowFrames => 'Kartpostallar';

  @override
  String get planRowPresets => 'Kayıtlı görünümler';

  @override
  String get planHas => 'var';

  @override
  String get planHasNot => 'yok';

  @override
  String get planOffShort => 'Henüz satışta değil. Fiyatlar değişebilir.';

  @override
  String get planOpenPersonalize => 'Süsle’de dene';

  @override
  String get planCurrent => 'Planın';

  @override
  String get planThroughPartner => 'Sevgilin sayesinde dahil';

  @override
  String get planPending => 'Satın alman mağazayı bekliyor.';

  @override
  String get planGrace => 'Mağaza yenileyemedi. Tekrar denerken planın çalışmaya devam eder.';

  @override
  String planCanceled(String date) {
    return 'Yenilenmeyecek. $date tarihine kadar senin.';
  }

  @override
  String planUntil(String date) {
    return '$date tarihinde yenilenir.';
  }

  @override
  String get planEnded => 'Planın bitti. Seçimlerin saklanır ve yenilersen geri gelir.';

  @override
  String planBuy(String plan) {
    return '$plan al';
  }

  @override
  String get planKeepFree => 'Free ile devam et';

  @override
  String get planOff => 'Henüz satışta değil. Her görünümü Süsle’de şimdiden deneyebilirsin.';

  @override
  String get planTest => 'Deneme mağazası. Gerçek para yok.';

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
  String get planRestore => 'Satın almaları geri yükle';

  @override
  String get planRestored => 'Satın almaların güncel';

  @override
  String get planNothing => 'Bu hesapta satın alma bulunamadı';

  @override
  String get planTerms =>
      'Abonelikler, mağazanda bir sonraki ödemeden en az bir gün önce iptal edene kadar yenilenir. Satın alma sana aittir. Eşleşme sürdükçe sevgilin de dahildir.';

  @override
  String get planLifetimeNote => 'Zaten aboneliğin mi var? Lifetime almak onu iptal etmez. Lütfen mağazanda bitir.';

  @override
  String get planLifetimeRunning => 'Süren bir aboneliğin var. Lifetime onu iptal etmez, bu yüzden mağazanda da bitir.';

  @override
  String get planNeedsAccount => 'Önce giriş yap ki plan senin olsun';

  @override
  String get planTestTitle => 'Deneme alışverişi';

  @override
  String planTestBody(String plan) {
    return 'Bu bir deneme sunucusu. $plan ödeme yapmadan açılır.';
  }

  @override
  String get planPrivacy => 'Satın almana ait bir kayıt ve bitiş tarihini saklarız, ödeme bilgisi saklamayız.';

  @override
  String get settingsAppearance => 'Görünüm ve widget’lar';

  @override
  String get settingsAccessibility =>
      'Yazı boyutu, kontrast ve hareket telefonunun ayarlarına uyar. Moly’nin renkleri her temada kolay okunur.';

  @override
  String get settingsLicences => 'Lisanslar';

  @override
  String settingsVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get legalTerms => 'Kullanım Koşulları';

  @override
  String get legalPrivacy => 'Gizlilik Politikası';

  @override
  String legalVersion(String date) {
    return '$date sürümü';
  }

  @override
  String get legalKeep => 'Kopyasını kaydet ya da paylaş';

  @override
  String get legalDraft => 'Bu bir taslak. Çift parantez içindeki bilgiler henüz eksik.';

  @override
  String agreeTerms(int age, String terms) {
    return 'En az $age yaşındayım ve $terms metnini kabul ediyorum.';
  }

  @override
  String get agreeMissing => 'Devam etmek için kutuyu işaretle';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get language => 'Dil';

  @override
  String get legalEnglish => 'Bu metin yalnızca İngilizce.';

  @override
  String get guide => 'Moly nasıl çalışır';

  @override
  String get guideSkip => 'Atla';

  @override
  String get guideNext => 'İleri';

  @override
  String get guideHow => 'Nasıl, göster';

  @override
  String get guideOpen => 'Widget’ları aç';

  @override
  String get guideShareBody => 'Tek dokunuş, sevgiline nasıl olduğunu gösterir.';

  @override
  String get guideLove => 'Biraz sevgi gönder';

  @override
  String get guideLoveBody => 'Sarılma, öpücük ya da sadece selam.';

  @override
  String get guideHold => 'Basılı tut';

  @override
  String get guideHoldBody => 'Ana ekranında boş bir yere.';

  @override
  String get guideEdit => 'Fırçaya dokun';

  @override
  String get guideEditBody => 'Bazı iPhone’larda Edit yazar.';

  @override
  String get guideMenu => 'Add Widget’a dokun';

  @override
  String get guideMenuBody => 'Listenin ilki.';

  @override
  String get guideFind => 'Moly’yi ara';

  @override
  String get guideFindBody => 'Adını yaz, sonra dokun.';

  @override
  String get guideSize => 'Bir boyut seç';

  @override
  String get guideSizeBody => 'Kaydır, sonra Add Widget’a dokun.';

  @override
  String get guideAdd => '“Widget ekle”ye dokun';

  @override
  String get guideAddBody => 'Moly’de, Widget’lar sayfasında.';

  @override
  String get guideAsk => 'Ana ekrana ekle';

  @override
  String get guideAskBody => 'Telefonun bir kez sorar. Hepsi bu.';

  @override
  String get errorPlan => 'Bu, planında yok.';

  @override
  String get togetherFor => 'Birlikte geçen süre:';

  @override
  String get togetherSinceToday => 'Bugünden beri birlikte';

  @override
  String get today => 'bugün';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count gün', one: '1 gün');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count yıl', one: '1 yıl');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days g';
  }

  @override
  String yearsShort(int years) {
    return '$years y';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years y $days g';
  }

  @override
  String get anniversaryAdd => 'Yıl dönümü ekle';

  @override
  String get anniversaryChange => 'Günü değiştir';

  @override
  String get anniversaryToday => 'Yıl dönümünüz kutlu olsun';

  @override
  String get anniversaryTitle => 'Ne zaman tanıştınız?';

  @override
  String anniversarySaved(String name) {
    return 'Sen ve $name için kaydedildi';
  }

  @override
  String get anniversaryRemoved => 'Yıl dönümü kaldırıldı';

  @override
  String get remove => 'Kaldır';

  @override
  String get save => 'Kaydet';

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
  String get errorLimit => 'Bir an en çok 24 saat sürebilir.';

  @override
  String get errorEnd => 'O saat çoktan geçti.';

  @override
  String get errorBillingOff => 'Satın alma henüz açık değil.';

  @override
  String get errorPurchase => 'Bu satın almayı doğrulayamadık. Hiçbir şey değişmedi.';

  @override
  String get widgetDescription => 'Sevgilinin karakteri ve paylaştığı an. Telefonun yenilenince değişir.';

  @override
  String get widgetOpen => 'Moly’yi aç';

  @override
  String get hugSent => 'Sarıldın';

  @override
  String get hiSent => 'Selam gönderildi';

  @override
  String sharedAt(String time) {
    return '$time paylaşıldı';
  }

  @override
  String togetherDays(int days) {
    return '$days gündür birlikte';
  }

  @override
  String togetherYears(int years) {
    return '$years yıldır birlikte';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '$years yıl $days gündür birlikte';
  }

  @override
  String get agoAfter => ' önce';

  @override
  String get widgetAsChosen => 'Moly’de seçilen';

  @override
  String get widgetLook => 'Görünüm';

  @override
  String get widgetLookBody => 'Bu widget için tasarım ve renk seç.';
}
