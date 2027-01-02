// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class StringsId extends Strings {
  StringsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Momen kecil penuh cinta.';

  @override
  String get retry => 'Coba lagi';

  @override
  String get cancel => 'Batal';

  @override
  String get back => 'Kembali';

  @override
  String get done => 'Selesai';

  @override
  String get settings => 'Pengaturan';

  @override
  String get signUpTitle => 'Gabung ke Moly';

  @override
  String get signInTitle => 'Selamat datang lagi';

  @override
  String get emailLabel => 'Alamat email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Kami akan mengirim kode 6 angka.';

  @override
  String get emailHelpMore => 'Tidak perlu kata sandi.';

  @override
  String get clear => 'Hapus';

  @override
  String get emailInvalid => 'Itu sepertinya bukan alamat email.';

  @override
  String get sendCode => 'Kirim kode';

  @override
  String get codeTitle => 'Cek emailmu';

  @override
  String get codeHelp => 'Masukkan kode 6 angka yang dikirim ke';

  @override
  String get codeMissing => 'Belum dapat kode?';

  @override
  String get codeResend => 'Kirim ulang kode';

  @override
  String get codeChangeEmail => 'Ganti alamat email';

  @override
  String get nameTitle => 'Siapa namamu?';

  @override
  String get nameHelp => 'Pilih nama yang akan dilihat\npasanganmu di Moly.';

  @override
  String get nameLabel => 'Nama depan atau panggilan';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Bisa diganti nanti.';

  @override
  String get nameSubmit => 'Buat akun';

  @override
  String stepOf(int step, int count) {
    return '$step dari $count';
  }

  @override
  String get codeLabel => 'Kode verifikasi';

  @override
  String get codeSubmit => 'Verifikasi email';

  @override
  String get codeAgain => 'Kirim kode baru';

  @override
  String get codeResent => 'Kode baru sedang dikirim';

  @override
  String get characterTitle => 'Versi kecil dirimu';

  @override
  String get characterHint => 'Begini kamu terlihat di ponselnya.';

  @override
  String get nicknameLabel => 'Nama panggilan';

  @override
  String get nicknameMissing => 'Pasanganmu memanggilmu apa?';

  @override
  String get optionBase => 'Karakter';

  @override
  String get optionSkin => 'Kulit';

  @override
  String get optionHairColor => 'Rambut';

  @override
  String get optionOutfitColor => 'Baju';

  @override
  String get outfitSets => 'Baju bermotif';

  @override
  String get outfitSetsBody => 'Cocok dengan tema. Pasanganmu melihat apa yang kamu pakai.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number dari $count';
  }

  @override
  String get characterSave => 'Ini aku';

  @override
  String get pairTitle => 'Saling menemukan';

  @override
  String get pairBody => 'Moly hanya untuk kalian berdua. Untuk terhubung, kalian berdua harus setuju.';

  @override
  String get pairCreate => 'Buat undangan';

  @override
  String get pairHaveCode => 'Aku punya kode';

  @override
  String get pairCodeLabel => 'Kode undangan';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Gabung';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'Pasangan terakhir sudah berakhir di ponsel ini. Biarkan Moly terbuka sampai online, supaya berakhir untuk kalian berdua.';

  @override
  String get needsPartnerTitle => 'Kamu perlu pasangan dulu';

  @override
  String get inviteTitle => 'Undang pasanganmu';

  @override
  String get inviteBody => 'Bagikan kode ini. Berlaku sekali, selama 15 menit.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Kode undangan $code';
  }

  @override
  String get inviteShare => 'Bagikan kode';

  @override
  String inviteShareText(String code) {
    return 'Aku membuat versi kecil diriku untuk layar utamamu. Terhubung di Moly, yuk? Kodeku $code';
  }

  @override
  String get inviteWaiting => 'Menunggu kode dimasukkan…';

  @override
  String get inviteCancel => 'Batalkan undangan';

  @override
  String get inviteClosedTitle => 'Undangan ini ditutup';

  @override
  String get inviteClosedBody => 'Sudah dipakai, dibatalkan, atau kedaluwarsa. Tidak ada yang dibagikan.';

  @override
  String get inviteFresh => 'Mulai lagi';

  @override
  String confirmTitle(String name) {
    return 'Terhubung dengan $name?';
  }

  @override
  String get confirmBody =>
      'Kalian akan berbagi karakter, momen, dan balasan, serta kapan dikirim. Siapa pun yang melihat ponsel bisa melihat widgetnya.';

  @override
  String get confirmNoLocation => 'Tanpa lokasi, tanpa “terakhir dilihat”';

  @override
  String get confirmAnytime => 'Bisa putus kapan saja';

  @override
  String get confirmYes => 'Konfirmasi';

  @override
  String get confirmNo => 'Tolak';

  @override
  String confirmWaiting(String name) {
    return 'Kamu sudah setuju. Menunggu $name…';
  }

  @override
  String get you => 'Kamu';

  @override
  String get togetherTitle => 'Kalian sudah berdua!';

  @override
  String get togetherBody => 'Sudut kecil di jendela ini milik kalian sekarang.';

  @override
  String get togetherHello => 'Kirim halo pertama';

  @override
  String get statusAwake => 'Sudah bangun';

  @override
  String get statusSleeping => 'Tidur';

  @override
  String get statusBusy => 'Lagi sibuk';

  @override
  String get statusMissingYou => 'Kangen kamu';

  @override
  String get statusFreeForCall => 'Bisa ditelepon';

  @override
  String get statusUnknown => 'Berbagi momen';

  @override
  String get statusNone => 'Belum ada momen';

  @override
  String get sayAwake => 'Aku sudah bangun!';

  @override
  String get saySleeping => 'Selamat malam';

  @override
  String get sayBusy => 'Lagi sibuk';

  @override
  String get sayMissingYou => 'Aku kangen kamu';

  @override
  String get sayFreeForCall => 'Boleh telepon?';

  @override
  String get sayOnMyWay => 'Aku di jalan!';

  @override
  String get sayTravelling => 'Aku lagi bepergian';

  @override
  String get sayNeedHug => 'Aku butuh pelukan';

  @override
  String get sayLoveYou => 'Aku sayang kamu';

  @override
  String get sayEating => 'Aku lagi makan';

  @override
  String get sayNone => 'Belum ada momen';

  @override
  String get sayHug => 'Peluk untukmu!';

  @override
  String get sayHi => 'Hai!';

  @override
  String get sayKiss => 'Cium untukmu!';

  @override
  String get sayMissYouToo => 'Aku juga kangen!';

  @override
  String get sayFreeNow => 'Aku sudah senggang!';

  @override
  String get gestureMissYouToo => 'Aku juga kangen';

  @override
  String get gestureHug => 'Peluk';

  @override
  String get gestureHi => 'Hai';

  @override
  String get gestureKiss => 'Cium';

  @override
  String get gestureFreeNow => 'Senggang';

  @override
  String get gestureBusyNow => 'Sibuk';

  @override
  String get sendMissYouToo => 'Aku juga kangen';

  @override
  String get sendHug => 'Kirim pelukan';

  @override
  String get sendHi => 'Sapa';

  @override
  String get sendKiss => 'Kirim ciuman';

  @override
  String get sendFreeNow => 'Aku sudah senggang';

  @override
  String get sendBusyNow => 'Lagi sibuk';

  @override
  String receivedMissYouToo(String name) {
    return '$name juga kangen kamu';
  }

  @override
  String receivedHi(String name) {
    return '$name menyapamu';
  }

  @override
  String receivedHug(String name) {
    return '$name mengirimmu pelukan';
  }

  @override
  String receivedKiss(String name) {
    return '$name mengirimmu ciuman';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name sudah senggang';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name lagi sibuk';
  }

  @override
  String receivedUnknown(String name) {
    return '$name memikirkanmu';
  }

  @override
  String until(String time) {
    return 'Sampai $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Offline · terakhir diperbarui $time';
  }

  @override
  String sendLove(String name) {
    return 'Kirim cinta untuk $name';
  }

  @override
  String fromPartner(String name) {
    return 'Dari $name';
  }

  @override
  String sentTo(String name) {
    return 'Terkirim ke $name';
  }

  @override
  String get editCharacter => 'Ubah karakterku';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count jam');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count mnt';
  }

  @override
  String get pausedBanner => 'Berbagi sedang dijeda. Lanjutkan di Pengaturan.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Sembunyikan di ponsel ini';

  @override
  String get settingsPrivacy => 'Berbagi';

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
  String get settingsPause => 'Jeda berbagi';

  @override
  String get settingsPauseBody =>
      'Menarik momen yang sedang kamu bagikan dan menghentikan yang baru. Pasanganmu hanya melihat karaktermu.';

  @override
  String get settingsAccount => 'Akun';

  @override
  String disconnect(String name) {
    return 'Putus dari $name';
  }

  @override
  String disconnectTitle(String name) {
    return 'Putus dari $name?';
  }

  @override
  String get disconnectBody =>
      'Berbagi berhenti untuk kalian berdua dan momen dihapus. Ponselnya mungkin masih menampilkan gambar terakhir sampai diperbarui. Untuk terhubung lagi, kalian berdua harus setuju lagi.';

  @override
  String get disconnectYes => 'Putuskan';

  @override
  String get logOut => 'Keluar';

  @override
  String get deleteAccount => 'Hapus akunku';

  @override
  String get deleteTitle => 'Hapus akunmu?';

  @override
  String get deleteBody =>
      'Hubungan kalian di Moly langsung berakhir dan kamu keluar di semua perangkat. Setelah 7 hari, alamat email, karakter, dan semuanya dihapus.\n\nBerubah pikiran? Masuk lagi sebelum itu dan akunmu tetap ada. Kalian harus terhubung lagi.';

  @override
  String get deleteSendCode => 'Kirimi aku kode';

  @override
  String get deleteCodeSent => 'Kami mengirim kode ke emailmu. Masukkan untuk menghapus akun.';

  @override
  String get deleteDone => 'Akunmu akan dihapus dalam 7 hari. Masuk sebelum itu untuk menyimpannya.';

  @override
  String get deleteCancelled => 'Selamat datang lagi! Akunmu tetap ada.';

  @override
  String get errorOffline => 'Sepertinya kamu offline. Coba lagi sebentar lagi.';

  @override
  String get errorNotSent => 'Gagal berbagi. Tidak ada yang terkirim, coba lagi.';

  @override
  String get errorCode => 'Kodenya salah atau sudah kedaluwarsa.';

  @override
  String get errorTooMany => 'Terlalu banyak percobaan. Tunggu beberapa menit.';

  @override
  String get errorSlow => 'Ini lebih lama dari biasanya, cek emailmu';

  @override
  String get errorMail => 'Email tidak bisa dikirim. Coba lagi nanti.';

  @override
  String get errorInviteClosed => 'Kode itu tidak berlaku lagi. Minta yang baru.';

  @override
  String get errorOwnInvite => 'Itu kodemu sendiri. Kirim ke pasanganmu.';

  @override
  String get errorAlreadyPaired => 'Salah satu dari kalian sudah terhubung dengan orang lain.';

  @override
  String get errorPaused => 'Berbagi sedang dijeda. Lanjutkan dulu di Pengaturan.';

  @override
  String get errorMomentPassed => 'Momen itu sudah lewat.';

  @override
  String get errorStatusChanged => 'Momenmu diubah di ponsel lain. Lihat dan coba lagi.';

  @override
  String get errorOther => 'Ada yang salah. Coba lagi.';

  @override
  String get welcomeTitle => 'Sedikit lebih dekat,\nmeski berjauhan.';

  @override
  String get welcomeBody => 'Kirim “aku kangen kamu” langsung ke layar utama pasanganmu.';

  @override
  String get welcomeGuest => 'Lihat sebagai tamu';

  @override
  String get welcomeStart => 'Buat akun';

  @override
  String get welcomeHaveAccount => 'Sudah punya akun?';

  @override
  String get welcomeSignIn => 'Masuk';

  @override
  String get tabHome => 'Beranda';

  @override
  String get tabWidgets => 'Widget';

  @override
  String get tabPersonalize => 'Hias';

  @override
  String previewPartner(String name) {
    return '$name, pasanganmu di pratinjau ini';
  }

  @override
  String previewWith(String name) {
    return 'Pratinjau dengan $name';
  }

  @override
  String get previewNote => 'Tidak ada yang dikirim.';

  @override
  String get previewNext => 'Lihat yang lain';

  @override
  String get previewConnect => 'Hubungkan dengan pasanganku';

  @override
  String get previewOnly => 'Hanya pratinjau · Tidak terkirim';

  @override
  String get previewReset => 'Atur ulang pratinjau';

  @override
  String get previewExit => 'Keluar dari pratinjau';

  @override
  String get previewSettings => 'Pratinjau';

  @override
  String get previewHelp => 'Kamu melihat-lihat tanpa akun. Yang kamu coba tetap di ponsel ini.';

  @override
  String get previewContinue => 'Lanjut melihat-lihat';

  @override
  String get needsPartnerBody =>
      'Bagian ini butuh kalian berdua. Undang pasanganmu, lalu momen dan pelukan kalian sampai ke ponsel masing-masing.';

  @override
  String get needsAccountTitle => 'Siap untuk yang asli?';

  @override
  String get needsAccountBody => 'Buat akun atau masuk, lalu undang pasanganmu. Tidak ada dari pratinjau yang dikirim.';

  @override
  String get explore => 'Lihat dulu';

  @override
  String get keepLookTitle => 'Simpan tampilan pratinjau?';

  @override
  String get keepLookBody => 'Kamu memilih warna dan kamar saat melihat-lihat. Pakai juga untuk akun ini?';

  @override
  String get keepLookYes => 'Simpan';

  @override
  String get keepLookNo => 'Mulai baru';

  @override
  String get statusInMeeting => 'Sedang rapat';

  @override
  String get statusStudying => 'Belajar';

  @override
  String get statusFocusing => 'Fokus penuh';

  @override
  String get statusOnMyWay => 'Di jalan';

  @override
  String get statusTravelling => 'Bepergian';

  @override
  String get statusTakingBreak => 'Istirahat';

  @override
  String get statusNeedHug => 'Butuh pelukan';

  @override
  String get statusThinkingOfYou => 'Memikirkanmu';

  @override
  String get statusLoveYou => 'Sayang kamu';

  @override
  String get statusEating => 'Makan';

  @override
  String get statusWorkingOut => 'Olahraga';

  @override
  String get statusWatching => 'Nonton';

  @override
  String get statusGaming => 'Main game';

  @override
  String get statusUnwell => 'Kurang enak badan';

  @override
  String get agoNow => 'Baru saja';

  @override
  String agoSeconds(int count) {
    return '$count dtk lalu';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count mnt lalu');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count jam lalu');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Kemarin';

  @override
  String agoSecondsSpoken(int count) {
    return '$count detik lalu';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count menit lalu');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count jam lalu');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'Sisa $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'besok $time';
  }

  @override
  String get momentsTitle => 'Momen';

  @override
  String get groupTogether => 'Bersama';

  @override
  String get groupFocus => 'Fokus';

  @override
  String get groupDaily => 'Setiap hari';

  @override
  String get yourMoment => 'Momenmu';

  @override
  String get shareMoment => 'Bagikan momen';

  @override
  String get firstMoment => 'Bagikan momen pertamamu';

  @override
  String get seeAll => 'Lihat semua';

  @override
  String get shareMissingYou => 'Kangen';

  @override
  String get shareFreeForCall => 'Boleh telepon?';

  @override
  String get shareSleeping => 'Selamat malam';

  @override
  String get shareWatching => 'Nonton';

  @override
  String get shareUnwell => 'Sakit';

  @override
  String get nothingYet => 'Belum ada momen';

  @override
  String minutesShort(int count) {
    return '$count mnt';
  }

  @override
  String hoursShort(int count) {
    return '$count jam';
  }

  @override
  String get howLong => 'Berapa lama?';

  @override
  String get untilWhen => 'Sampai jam berapa?';

  @override
  String get custom => 'Atur sendiri';

  @override
  String get customMinutes => 'Menit, dari 5 sampai 1440';

  @override
  String visibleTo(String time, String name) {
    return 'Sampai $time · terlihat oleh $name';
  }

  @override
  String get share => 'Bagikan';

  @override
  String addMinutes(int count) {
    return '+$count mnt';
  }

  @override
  String get changeEnd => 'Ubah waktu selesai';

  @override
  String get endNow => 'Akhiri sekarang';

  @override
  String replaceTitle(String moment) {
    return 'Ganti “$moment”?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Hanya satu momen sekaligus. $name akan melihat “$next”.';
  }

  @override
  String get replaceYes => 'Ganti';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Momen berakhir';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Sekarang sampai $time';
  }

  @override
  String get widgetsTitle => 'Widget';

  @override
  String widgetsBody(String name) {
    return '$name di layar utamamu. Gambar berganti saat ponselmu diperbarui, dan itu bisa agak lama.';
  }

  @override
  String get widgetAdd => 'Tambah widget';

  @override
  String get widgetCustomize => 'Hias widget';

  @override
  String get widgetLater => 'Nanti saja';

  @override
  String get widgetSmall => 'Kecil';

  @override
  String get widgetWide => 'Lebar';

  @override
  String get widgetSize => 'Ukuran';

  @override
  String get widgetColor => 'Warna';

  @override
  String get widgetSignature => 'Asli';

  @override
  String get widgetMatchApp => 'Seperti aplikasi';

  @override
  String get widgetMatchMoment => 'Seperti momen';

  @override
  String get widgetOnHome => 'Di layar utamamu';

  @override
  String get widgetNew => 'Widget baru';

  @override
  String get widgetDesign => 'Desain';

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
  String get widgetApplied => 'Tersimpan. Widgetmu sedang digambar ulang.';

  @override
  String get widgetAsked => 'Ponselmu bertanya apakah mau ditambahkan.';

  @override
  String get widgetPlaced => 'Sudah ada di layar utamamu';

  @override
  String get widgetManual =>
      '1. Tekan lama tempat kosong di layar utama.\n2. Ketuk Widget dan cari Moly.\n3. Seret widget ke tempat yang kamu mau.\nLalu pilih desainnya di sini.';

  @override
  String get widgetManualIos =>
      'Widgetmu memakai tampilan yang kamu pilih di sini. Untuk mengubah satu saja, tekan lama lalu ketuk Edit Widget.';

  @override
  String get widgetManualTitle => 'Tambah sendiri';

  @override
  String get widgetName => 'Tampilkan panggilan';

  @override
  String get widgetDays => 'Tampilkan hari jadi';

  @override
  String get widgetDaysBody => 'Di widget lebar';

  @override
  String get widgetCalm => 'Hiasan lebih sedikit';

  @override
  String get widgetHideBody =>
      'Setiap widget Moly menampilkan hati, bukan pasanganmu. Kamu tetap berbagi seperti biasa.';

  @override
  String widgetHint(String name) {
    return 'Lihat $name tanpa membuka Moly.';
  }

  @override
  String get designPinkHeart => 'Hati merah muda';

  @override
  String get designMoonlight => 'Cahaya bulan';

  @override
  String get designBloom => 'Mekar';

  @override
  String get designPostcard => 'Kartu pos';

  @override
  String get designSimple => 'Sederhana';

  @override
  String get designWindowSeat => 'Di tepi jendela';

  @override
  String get designLoveLetter => 'Surat cinta';

  @override
  String get designStorybook => 'Buku cerita';

  @override
  String get designHeartLocket => 'Liontin hati';

  @override
  String get designNightGarden => 'Taman malam';

  @override
  String get personalizeTitle => 'Jadikan milikmu';

  @override
  String get personalizeBody => 'Hanya ponsel ini yang berubah. Tampilan pasanganmu tetap sama.';

  @override
  String get personalizeHint => 'Warna, kamar, dan kartu pos, hanya untuk ponsel ini.';

  @override
  String get personalizeOpen => 'Hias';

  @override
  String get previewHome => 'Beranda';

  @override
  String get previewPostcard => 'Kartu pos';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Tema';

  @override
  String get themeBlush => 'Merona';

  @override
  String get themeLavender => 'Lavender';

  @override
  String get themeSage => 'Sage';

  @override
  String get themeMidnight => 'Tengah malam';

  @override
  String get themePicnic => 'Piknik persik';

  @override
  String get themeCafe => 'Kafe hujan';

  @override
  String get themeRose => 'Taman mawar';

  @override
  String get themeStarglow => 'Kilau bintang';

  @override
  String get themeCherry => 'Sakura';

  @override
  String get themeOcean => 'Angin laut';

  @override
  String get themeAutumn => 'Surat musim gugur';

  @override
  String get themeWinter => 'Kilau musim dingin';

  @override
  String get frames => 'Kartu pos';

  @override
  String get framePaper => 'Kertas';

  @override
  String get frameHeart => 'Hati';

  @override
  String get framePearl => 'Mutiara';

  @override
  String get frameRibbon => 'Pita';

  @override
  String get brightness => 'Terang dan gelap';

  @override
  String get brightnessSystem => 'Seperti ponselku';

  @override
  String get brightnessLight => 'Terang';

  @override
  String get brightnessDark => 'Gelap';

  @override
  String get rooms => 'Latar';

  @override
  String get roomTheme => 'Kamar tema';

  @override
  String get roomDay => 'Kamar bercahaya bulan di malam hari';

  @override
  String get roomDayBody => 'Dari jam 19 sampai 6, menurut jam ponsel ini.';

  @override
  String get accent => 'Warna sendiri';

  @override
  String get accentNone => 'Warna tema';

  @override
  String get accentUnfit => 'Warna ini sulit dibaca di sini. Coba yang lebih gelap atau terang.';

  @override
  String get characters => 'Karakter';

  @override
  String get charactersBody => 'Versi kecil dirimu. Pasanganmu melihatnya.';

  @override
  String get shortcuts => 'Pintasan';

  @override
  String get shortcutsBody => 'Muncul pertama di Beranda. Seret untuk mengurutkan, geser ke kiri untuk menghapus.';

  @override
  String get shortcutAdd => 'Tambah pintasan';

  @override
  String get shortcutChange => 'Ubah pintasan';

  @override
  String get shortcutRemove => 'Hapus';

  @override
  String get shortcutPick => 'Pilih favoritmu';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count dari $most tempat di Beranda';
  }

  @override
  String get ownTitle => 'Buatanmu';

  @override
  String get ownNew => 'Baru';

  @override
  String get ownPage => 'Momen buatanmu';

  @override
  String get ownPictures => 'Gambar';

  @override
  String get ownEmoji => 'Emoji';

  @override
  String get ownAnyEmoji => 'Emoji lain';

  @override
  String get ownHint => 'Memasak';

  @override
  String get ownMade => 'Sematkan di Beranda atau ubah urutannya.';

  @override
  String get ownDeleteBody => 'Juga hilang dari Berandamu.';

  @override
  String get ownEdit => 'Ubah momen';

  @override
  String get usualLength => 'Durasi biasa';

  @override
  String get favoriteReply => 'Balasan favorit';

  @override
  String get favoriteReplyNone => 'Yang cocok saja';

  @override
  String get presets => 'Tampilanku';

  @override
  String presetsBody(int count, int limit) {
    return '$count dari $limit tersimpan';
  }

  @override
  String get presetSave => 'Simpan tampilan ini';

  @override
  String get presetName => 'Nama';

  @override
  String get presetRename => 'Ganti nama';

  @override
  String get presetDelete => 'Hapus';

  @override
  String presetOptions(String name) {
    return 'Pilihan untuk $name';
  }

  @override
  String presetLimit(int limit) {
    return 'Kamu punya $limit tersimpan. Paket lebih besar punya tempat lebih banyak.';
  }

  @override
  String get presetReadOnly => 'Dari paketmu sebelumnya. Bisa dipakai atau dihapus.';

  @override
  String get presetDeleteBody => 'Hanya tampilan tersimpan ini yang hilang. Moly tetap seperti sekarang.';

  @override
  String presetDeleteTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get schedule => 'Jadwal';

  @override
  String scheduleBody(int count) {
    return 'Beralih ke tampilan tersimpan pada jam tertentu. Hingga $count.';
  }

  @override
  String get scheduleActive =>
      'Jadwalmu sedang memilih tampilan. Yang kamu terapkan di sini terlihat saat jadwal kosong.';

  @override
  String get scheduleAdd => 'Tambah waktu';

  @override
  String get scheduleNeedsPreset => 'Simpan tampilan dulu';

  @override
  String get apply => 'Terapkan';

  @override
  String get applied => 'Tersimpan di ponsel ini';

  @override
  String get reset => 'Atur ulang';

  @override
  String get resetTitle => 'Atur ulang tampilan Moly?';

  @override
  String get resetBody => 'Warna, kamar, kartu pos, dan pintasan kembali ke awal. Tampilan tersimpan tetap ada.';

  @override
  String includedIn(String plan) {
    return 'Termasuk di $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'Tampilan ini memakai sesuatu dari $plan. Kamu tetap bisa melihatnya di sini.';
  }

  @override
  String get seePlans => 'Lihat paket';

  @override
  String get plans => 'Paket';

  @override
  String get plansTitle => 'Pilih yang cocok untuk kalian';

  @override
  String get plansBody => 'Semua yang menghubungkan kalian gratis untuk berdua. Paket hanya menambah cara menghias.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Tidak perlu bayar';

  @override
  String get planFreeBody => 'Semua momen, timer, balasan, pasangan, dan privasi. Kedua widget bergambar.';

  @override
  String get planMonthly => 'Bulanan';

  @override
  String get planYearly => 'Tahunan';

  @override
  String planInstead(String price, String before) {
    return '$price, bukan $before untuk dua belas bulan satuan';
  }

  @override
  String planSave(int percent) {
    return 'Hemat $percent%';
  }

  @override
  String get planOnce => 'Bayar sekali, milikmu';

  @override
  String planOncePrice(String price) {
    return '$price sekali';
  }

  @override
  String planPerMonth(String price) {
    return '$price per bulan';
  }

  @override
  String planPerYear(String price) {
    return '$price per tahun';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets desain widget, $themes tema, $rooms kamar';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits baju serasi, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(presets, locale: localeName, other: '$presets tampilan tersimpan');
    return '$frames kartu pos, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Warna sendiri dan jadwal untuk tampilanmu';

  @override
  String get planLifetime => 'Semua di Pro, selamanya';

  @override
  String get planCovers => 'Untuk kalian berdua';

  @override
  String planAll(String plan) {
    return 'Semua di $plan';
  }

  @override
  String planMoreThemes(int count) {
    return '$count tema lagi, masing-masing dengan kamarnya';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames kartu pos lagi dan $outfits baju bermotif';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count desain widget lagi';
  }

  @override
  String planMorePresets(int count) {
    return 'Hingga $count tampilan tersimpan';
  }

  @override
  String get planNoSubscription => 'Sekali bayar, tanpa langganan';

  @override
  String get planWidgets => 'Desain widget';

  @override
  String get planCompare => 'Perbandingan';

  @override
  String get planCompareNote => 'Lifetime punya semua yang ada di Pro.';

  @override
  String get planRowMonth => 'Harga per bulan';

  @override
  String get planRowYear => 'Harga per tahun';

  @override
  String get planRowMoments => 'Momen, balasan, dan pasangan';

  @override
  String get planRowWidgets => 'Desain widget';

  @override
  String get planRowThemes => 'Tema dan kamar';

  @override
  String get planRowFrames => 'Kartu pos';

  @override
  String get planRowPresets => 'Tampilan tersimpan';

  @override
  String get planHas => 'ya';

  @override
  String get planHasNot => 'tidak';

  @override
  String get planOffShort => 'Belum dijual. Harga bisa berubah.';

  @override
  String get planOpenPersonalize => 'Coba di Hias';

  @override
  String get planCurrent => 'Paketmu';

  @override
  String get planThroughPartner => 'Termasuk lewat pasanganmu';

  @override
  String get planPending => 'Pembelianmu menunggu toko.';

  @override
  String get planGrace => 'Toko gagal memperpanjang. Paketmu tetap berjalan sambil dicoba lagi.';

  @override
  String planCanceled(String date) {
    return 'Tidak diperpanjang. Milikmu sampai $date.';
  }

  @override
  String planUntil(String date) {
    return 'Diperpanjang pada $date.';
  }

  @override
  String get planEnded => 'Paketmu sudah berakhir. Pilihanmu tersimpan dan kembali jika diperpanjang.';

  @override
  String planBuy(String plan) {
    return 'Ambil $plan';
  }

  @override
  String get planKeepFree => 'Tetap di Free';

  @override
  String get planOff => 'Belum dijual. Kamu sudah bisa mencoba semua tampilan di Hias.';

  @override
  String get planTest => 'Toko uji coba. Bukan uang asli.';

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
  String get planRestore => 'Pulihkan pembelian';

  @override
  String get planRestored => 'Pembelianmu sudah terbaru';

  @override
  String get planNothing => 'Tidak ada pembelian untuk akun ini';

  @override
  String get planTerms =>
      'Langganan diperpanjang sampai kamu membatalkannya di toko, paling lambat sehari sebelum pembayaran berikutnya. Pembelian ini milikmu. Pasanganmu termasuk selama kalian terhubung.';

  @override
  String get planLifetimeNote => 'Sudah berlangganan? Membeli Lifetime tidak membatalkannya. Akhiri di toko.';

  @override
  String get planLifetimeRunning =>
      'Kamu punya langganan aktif. Lifetime tidak membatalkannya, jadi akhiri juga di toko.';

  @override
  String get planNeedsAccount => 'Masuk dulu, supaya paket ini milikmu';

  @override
  String get planTestTitle => 'Pembelian uji coba';

  @override
  String planTestBody(String plan) {
    return 'Ini server uji coba. $plan aktif tanpa membayar.';
  }

  @override
  String get planPrivacy => 'Kami menyimpan referensi pembelian dan tanggal berakhirnya, bukan data pembayaran.';

  @override
  String get settingsAppearance => 'Tampilan dan widget';

  @override
  String get settingsAccessibility =>
      'Ukuran teks, kontras, dan gerakan mengikuti pengaturan ponselmu. Warna Moly tetap mudah dibaca di setiap tema.';

  @override
  String get settingsLicences => 'Lisensi';

  @override
  String settingsVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get legalTerms => 'Ketentuan Penggunaan';

  @override
  String get legalPrivacy => 'Kebijakan Privasi';

  @override
  String legalVersion(String date) {
    return 'Versi $date';
  }

  @override
  String get legalKeep => 'Simpan atau bagikan salinan';

  @override
  String get legalDraft => 'Ini masih draf. Data dalam kurung ganda belum lengkap.';

  @override
  String agreeTerms(int age, String terms) {
    return 'Umurku minimal $age tahun dan aku menyetujui $terms.';
  }

  @override
  String get agreeMissing => 'Centang kotaknya untuk lanjut';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get language => 'Bahasa';

  @override
  String get legalEnglish => 'Teks ini hanya ada dalam bahasa Inggris.';

  @override
  String get guide => 'Cara kerja Moly';

  @override
  String get guideSkip => 'Lewati';

  @override
  String get guideNext => 'Lanjut';

  @override
  String get guideHow => 'Tunjukkan caranya';

  @override
  String get guideOpen => 'Buka Widget';

  @override
  String get guideShareBody => 'Satu ketukan memberi tahu pasanganmu kabarmu.';

  @override
  String get guideLove => 'Kirim sedikit cinta';

  @override
  String get guideLoveBody => 'Pelukan, ciuman, atau sekadar hai.';

  @override
  String get guideHold => 'Tekan lama';

  @override
  String get guideHoldBody => 'Tempat kosong di layar utamamu.';

  @override
  String get guideEdit => 'Ketuk ikon kuas';

  @override
  String get guideEditBody => 'Di beberapa iPhone tulisannya Edit.';

  @override
  String get guideMenu => 'Ketuk Add Widget';

  @override
  String get guideMenuBody => 'Itu pilihan pertama.';

  @override
  String get guideFind => 'Cari Moly';

  @override
  String get guideFindBody => 'Ketik namanya, lalu ketuk.';

  @override
  String get guideSize => 'Pilih ukuran';

  @override
  String get guideSizeBody => 'Geser, lalu ketuk Add Widget.';

  @override
  String get guideAdd => 'Ketuk “Tambah widget”';

  @override
  String get guideAddBody => 'Di Moly, di halaman Widget.';

  @override
  String get guideAsk => 'Tambah ke layar utama';

  @override
  String get guideAskBody => 'Ponselmu bertanya sekali. Itu saja.';

  @override
  String get errorPlan => 'Itu tidak ada di paketmu.';

  @override
  String get togetherFor => 'Bersama selama';

  @override
  String get togetherSinceToday => 'Bersama sejak hari ini';

  @override
  String get today => 'hari ini';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hari');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tahun');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days hr';
  }

  @override
  String yearsShort(int years) {
    return '$years th';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years th $days hr';
  }

  @override
  String get anniversaryAdd => 'Tambah hari jadi';

  @override
  String get anniversaryChange => 'Ubah tanggal';

  @override
  String get anniversaryToday => 'Selamat hari jadi';

  @override
  String get anniversaryTitle => 'Kapan kalian bertemu?';

  @override
  String anniversarySaved(String name) {
    return 'Tersimpan untukmu dan $name';
  }

  @override
  String get anniversaryRemoved => 'Hari jadi dihapus';

  @override
  String get remove => 'Hapus';

  @override
  String get save => 'Simpan';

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
  String get errorLimit => 'Satu momen paling lama 24 jam.';

  @override
  String get errorEnd => 'Waktu itu sudah lewat.';

  @override
  String get errorBillingOff => 'Pembelian belum diaktifkan.';

  @override
  String get errorPurchase => 'Pembelian itu tidak bisa dipastikan. Tidak ada yang berubah.';

  @override
  String get widgetDescription => 'Karakter pasanganmu dan momen yang dibagikan. Berganti saat ponselmu diperbarui.';

  @override
  String get widgetOpen => 'Buka Moly';

  @override
  String get hugSent => 'Pelukan terkirim';

  @override
  String get hiSent => 'Sapaan terkirim';

  @override
  String sharedAt(String time) {
    return 'Dibagikan $time';
  }

  @override
  String togetherDays(int days) {
    return '$days hari bersama';
  }

  @override
  String togetherYears(int years) {
    return '$years tahun bersama';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '$years tahun $days hari bersama';
  }

  @override
  String get agoAfter => ' lalu';

  @override
  String get widgetAsChosen => 'Seperti di Moly';

  @override
  String get widgetLook => 'Tampilan';

  @override
  String get widgetLookBody => 'Pilih desain dan warna untuk widget ini.';
}
