// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class StringsJa extends Strings {
  StringsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => '小さな愛のひととき。';

  @override
  String get retry => 'もう一度';

  @override
  String get cancel => 'キャンセル';

  @override
  String get back => '戻る';

  @override
  String get done => '完了';

  @override
  String get settings => '設定';

  @override
  String get signUpTitle => 'Molyをはじめる';

  @override
  String get signInTitle => 'おかえりなさい';

  @override
  String get emailLabel => 'メールアドレス';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => '6桁のコードをメールで送ります。';

  @override
  String get emailHelpMore => 'パスワードは不要です。';

  @override
  String get clear => '消去';

  @override
  String get emailInvalid => 'メールアドレスではないようです。';

  @override
  String get sendCode => 'コードを送る';

  @override
  String get codeTitle => 'メールを確認';

  @override
  String get codeHelp => '6桁のコードを入力してください。送信先：';

  @override
  String get codeMissing => 'コードが届きませんか？';

  @override
  String get codeResend => 'コードを再送';

  @override
  String get codeChangeEmail => 'メールアドレスを変更';

  @override
  String get nameTitle => 'お名前は？';

  @override
  String get nameHelp => 'パートナーがMolyで見る\n名前を選んでください。';

  @override
  String get nameLabel => '名前またはニックネーム';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'あとで変更できます。';

  @override
  String get nameSubmit => 'アカウントを作る';

  @override
  String stepOf(int step, int count) {
    return '$count中$step';
  }

  @override
  String get codeLabel => '確認コード';

  @override
  String get codeSubmit => 'メールを確認する';

  @override
  String get codeAgain => '新しいコードを送る';

  @override
  String get codeResent => '新しいコードを送りました';

  @override
  String get characterTitle => '小さなあなた';

  @override
  String get characterHint => '相手のスマホではこう見えます。';

  @override
  String get nicknameLabel => 'ニックネーム';

  @override
  String get nicknameMissing => 'パートナーに何と呼ばれていますか？';

  @override
  String get optionBase => 'キャラクター';

  @override
  String get optionSkin => '肌';

  @override
  String get optionHairColor => '髪';

  @override
  String get optionOutfitColor => '服';

  @override
  String get outfitSets => '柄の服';

  @override
  String get outfitSetsBody => 'テーマに合っています。あなたの服はパートナーにも見えます。';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $count中$number';
  }

  @override
  String get characterSave => 'これが私';

  @override
  String get pairTitle => 'お互いを見つけよう';

  @override
  String get pairBody => 'Molyは二人だけのもの。つながるには二人の「はい」が必要です。';

  @override
  String get pairCreate => '招待を作る';

  @override
  String get pairHaveCode => 'コードを持っている';

  @override
  String get pairCodeLabel => '招待コード';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'つながる';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending => 'このスマホでは前のペアが終わりました。二人とも終わるように、オンラインになるまでMolyを開いておいてください。';

  @override
  String get needsPartnerTitle => 'まずはパートナーが必要です';

  @override
  String get inviteTitle => '大切な人を招待';

  @override
  String get inviteBody => 'このコードを送ってください。1回だけ、15分間使えます。';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return '招待コード $code';
  }

  @override
  String get inviteShare => 'コードを送る';

  @override
  String inviteShareText(String code) {
    return 'あなたのホーム画面に小さな私を作ったよ。Molyでつながらない？コードは $code';
  }

  @override
  String get inviteWaiting => '相手の入力を待っています…';

  @override
  String get inviteCancel => '招待を取り消す';

  @override
  String get inviteClosedTitle => 'この招待は終了しました';

  @override
  String get inviteClosedBody => '使用済み、取り消し、または期限切れです。何も共有されていません。';

  @override
  String get inviteFresh => '最初からやり直す';

  @override
  String confirmTitle(String name) {
    return '$nameとつながりますか？';
  }

  @override
  String get confirmBody => 'キャラクター、ひととき、返事と、その送信時刻を共有します。スマホを見た人にはウィジェットが見えることがあります。';

  @override
  String get confirmNoLocation => '位置情報も「最終オンライン」もなし';

  @override
  String get confirmAnytime => 'いつでも解除できます';

  @override
  String get confirmYes => 'つながる';

  @override
  String get confirmNo => '断る';

  @override
  String confirmWaiting(String name) {
    return '「はい」を送りました。$nameを待っています…';
  }

  @override
  String get you => 'あなた';

  @override
  String get togetherTitle => '二人になりました！';

  @override
  String get togetherBody => 'この窓辺の席は、もう二人のものです。';

  @override
  String get togetherHello => 'はじめての「やあ」を送る';

  @override
  String get statusAwake => '起きてる';

  @override
  String get statusSleeping => 'おやすみ中';

  @override
  String get statusBusy => '今いそがしい';

  @override
  String get statusMissingYou => '会いたい';

  @override
  String get statusFreeForCall => '電話できるよ';

  @override
  String get statusUnknown => 'ひとときを共有中';

  @override
  String get statusNone => '共有はありません';

  @override
  String get sayAwake => '起きたよ！';

  @override
  String get saySleeping => 'おやすみ';

  @override
  String get sayBusy => '今いそがしい';

  @override
  String get sayMissingYou => '会いたいな';

  @override
  String get sayFreeForCall => '電話できる？';

  @override
  String get sayOnMyWay => '向かってるよ！';

  @override
  String get sayTravelling => '旅行中だよ';

  @override
  String get sayNeedHug => 'ハグがほしい';

  @override
  String get sayLoveYou => '大好き';

  @override
  String get sayEating => 'ごはん中';

  @override
  String get sayNone => 'まだありません';

  @override
  String get sayHug => 'あなたにハグ！';

  @override
  String get sayHi => 'やあ！';

  @override
  String get sayKiss => 'あなたにキス！';

  @override
  String get sayMissYouToo => '私も会いたい！';

  @override
  String get sayFreeNow => 'もう空いてるよ！';

  @override
  String get gestureMissYouToo => '私も会いたい';

  @override
  String get gestureHug => 'ハグ';

  @override
  String get gestureHi => 'やあ';

  @override
  String get gestureKiss => 'キス';

  @override
  String get gestureFreeNow => '空いたよ';

  @override
  String get gestureBusyNow => 'いそがしい';

  @override
  String get sendMissYouToo => '私も会いたい';

  @override
  String get sendHug => 'ハグを送る';

  @override
  String get sendHi => 'あいさつする';

  @override
  String get sendKiss => 'キスを送る';

  @override
  String get sendFreeNow => 'もう空いてるよ';

  @override
  String get sendBusyNow => '今いそがしい';

  @override
  String receivedMissYouToo(String name) {
    return '$nameも会いたがっています';
  }

  @override
  String receivedHi(String name) {
    return '$nameから「やあ」';
  }

  @override
  String receivedHug(String name) {
    return '$nameからハグが届きました';
  }

  @override
  String receivedKiss(String name) {
    return '$nameからキスが届きました';
  }

  @override
  String receivedFreeNow(String name) {
    return '$nameは今空いています';
  }

  @override
  String receivedBusyNow(String name) {
    return '$nameは今いそがしいです';
  }

  @override
  String receivedUnknown(String name) {
    return '$nameがあなたを想っています';
  }

  @override
  String until(String time) {
    return '$timeまで';
  }

  @override
  String lastUpdated(String time) {
    return 'オフライン · 最終更新 $time';
  }

  @override
  String sendLove(String name) {
    return '$nameに愛を送る';
  }

  @override
  String fromPartner(String name) {
    return '$nameより';
  }

  @override
  String sentTo(String name) {
    return '$nameに送りました';
  }

  @override
  String get editCharacter => 'キャラクターを編集';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count時間');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count分';
  }

  @override
  String get pausedBanner => '共有は一時停止中です。設定から再開できます。';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'このスマホで隠す';

  @override
  String get settingsPrivacy => '共有';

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
  String get settingsPause => '共有を一時停止';

  @override
  String get settingsPauseBody => '今の共有を取り消し、新しいひとときも止めます。パートナーにはキャラクターだけが見えます。';

  @override
  String get settingsAccount => 'アカウント';

  @override
  String disconnect(String name) {
    return '$nameとのペアを解除';
  }

  @override
  String disconnectTitle(String name) {
    return '$nameとのペアを解除しますか？';
  }

  @override
  String get disconnectBody => '二人とも共有が止まり、共有したひとときは削除されます。相手のスマホには更新まで最後の画像が残ることがあります。もう一度つながるには、二人の新しい「はい」が必要です。';

  @override
  String get disconnectYes => '解除する';

  @override
  String get logOut => 'ログアウト';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteTitle => 'アカウントを削除しますか？';

  @override
  String get deleteBody =>
      'ペアは二人ともすぐに終わり、すべての端末からログアウトします。7日後にメールアドレス、キャラクター、その他すべてが消去されます。\n\n気が変わったら、それまでにログインすればアカウントは残ります。ペアはつなぎ直しになります。';

  @override
  String get deleteSendCode => 'コードをメールで送る';

  @override
  String get deleteCodeSent => 'メールにコードを送りました。入力するとアカウントが削除されます。';

  @override
  String get deleteDone => 'アカウントは7日後に消去されます。残すにはそれまでにログインしてください。';

  @override
  String get deleteCancelled => 'おかえりなさい！アカウントは残ります。';

  @override
  String get errorOffline => 'オフラインのようです。少し待ってもう一度お試しください。';

  @override
  String get errorNotSent => '共有できませんでした。何も送られていません。もう一度お試しください。';

  @override
  String get errorCode => 'コードが違うか、期限切れです。';

  @override
  String get errorTooMany => '試した回数が多すぎます。数分お待ちください。';

  @override
  String get errorSlow => 'いつもより時間がかかっています。メールを確認してください';

  @override
  String get errorMail => 'メールを送れませんでした。少し待ってお試しください。';

  @override
  String get errorInviteClosed => 'そのコードはもう使えません。新しいコードをもらってください。';

  @override
  String get errorOwnInvite => 'それはあなたのコードです。パートナーに送ってください。';

  @override
  String get errorAlreadyPaired => 'どちらかがすでに別の人とつながっています。';

  @override
  String get errorPaused => '共有は一時停止中です。先に設定で再開してください。';

  @override
  String get errorMomentPassed => 'そのひとときはもう過ぎました。';

  @override
  String get errorStatusChanged => '別のスマホでひとときが変更されました。確認してもう一度お試しください。';

  @override
  String get errorOther => '問題が起きました。もう一度お試しください。';

  @override
  String get welcomeTitle => '離れていても、\nもう少し近くに。';

  @override
  String get welcomeBody => 'そっと「会いたい」を、パートナーのホーム画面へ直接届けよう。';

  @override
  String get welcomeGuest => 'ゲストとして見てみる';

  @override
  String get welcomeStart => 'アカウントを作る';

  @override
  String get welcomeHaveAccount => 'アカウントをお持ちですか？';

  @override
  String get welcomeSignIn => 'ログイン';

  @override
  String get tabHome => 'ホーム';

  @override
  String get tabWidgets => 'ウィジェット';

  @override
  String get tabPersonalize => 'かざる';

  @override
  String previewPartner(String name) {
    return '$name、このプレビューのパートナー';
  }

  @override
  String previewWith(String name) {
    return '$nameとのプレビュー';
  }

  @override
  String get previewNote => '何も送信されません。';

  @override
  String get previewNext => 'ほかを見る';

  @override
  String get previewConnect => 'パートナーとつながる';

  @override
  String get previewOnly => 'プレビューのみ · 送信なし';

  @override
  String get previewReset => 'プレビューをリセット';

  @override
  String get previewExit => 'プレビューを終える';

  @override
  String get previewSettings => 'プレビュー';

  @override
  String get previewHelp => 'アカウントなしで見ています。試したことはこのスマホにだけ残ります。';

  @override
  String get previewContinue => 'もう少し見る';

  @override
  String get needsPartnerBody => 'ここから先は二人が必要です。大切な人を招待すると、ひとときやハグがお互いのスマホに届きます。';

  @override
  String get needsAccountTitle => '本番をはじめますか？';

  @override
  String get needsAccountBody => 'アカウントを作るかログインして、大切な人を招待しましょう。プレビューの内容は送られません。';

  @override
  String get explore => 'まず見てみる';

  @override
  String get keepLookTitle => 'プレビューの見た目を残しますか？';

  @override
  String get keepLookBody => '見ているときに色と部屋を選びました。このアカウントでも使いますか？';

  @override
  String get keepLookYes => '残す';

  @override
  String get keepLookNo => '最初から';

  @override
  String get statusInMeeting => '会議中';

  @override
  String get statusStudying => '勉強中';

  @override
  String get statusFocusing => '集中してる';

  @override
  String get statusOnMyWay => '移動中';

  @override
  String get statusTravelling => '旅行中';

  @override
  String get statusTakingBreak => '休憩中';

  @override
  String get statusNeedHug => 'ハグがほしい';

  @override
  String get statusThinkingOfYou => 'あなたを想ってる';

  @override
  String get statusLoveYou => '大好き';

  @override
  String get statusEating => 'ごはん中';

  @override
  String get statusWorkingOut => '運動中';

  @override
  String get statusWatching => 'ドラマ鑑賞中';

  @override
  String get statusGaming => 'ゲーム中';

  @override
  String get statusUnwell => '体調がよくない';

  @override
  String get agoNow => 'たった今';

  @override
  String agoSeconds(int count) {
    return '$count秒前';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count分前');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count時間前');
    return '$_temp0';
  }

  @override
  String get agoYesterday => '昨日';

  @override
  String agoSecondsSpoken(int count) {
    return '$count秒前';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count分前');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count時間前');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'あと$time';
  }

  @override
  String tomorrowAt(String time) {
    return '明日 $time';
  }

  @override
  String get momentsTitle => 'ひととき';

  @override
  String get groupTogether => 'ふたり';

  @override
  String get groupFocus => '集中';

  @override
  String get groupDaily => '毎日';

  @override
  String get yourMoment => 'あなたのひととき';

  @override
  String get shareMoment => 'ひとときを共有';

  @override
  String get firstMoment => 'はじめてのひとときを共有';

  @override
  String get seeAll => 'すべて見る';

  @override
  String get shareMissingYou => '会いたい';

  @override
  String get shareFreeForCall => '電話できる？';

  @override
  String get shareSleeping => 'おやすみ';

  @override
  String get shareWatching => 'ドラマ';

  @override
  String get shareUnwell => '体調不良';

  @override
  String get nothingYet => 'まだありません';

  @override
  String minutesShort(int count) {
    return '$count分';
  }

  @override
  String hoursShort(int count) {
    return '$count時間';
  }

  @override
  String get howLong => 'どのくらい？';

  @override
  String get untilWhen => '何時まで？';

  @override
  String get custom => 'カスタム';

  @override
  String get customMinutes => '5〜1440分';

  @override
  String visibleTo(String time, String name) {
    return '$timeまで · $nameに表示';
  }

  @override
  String get share => '共有する';

  @override
  String addMinutes(int count) {
    return '+$count分';
  }

  @override
  String get changeEnd => '終了時刻を変更';

  @override
  String get endNow => '今すぐ終える';

  @override
  String replaceTitle(String moment) {
    return '「$moment」を置き換えますか？';
  }

  @override
  String replaceBody(String name, String next) {
    return '共有できるひとときは一度に一つです。$nameには「$next」が表示されます。';
  }

  @override
  String get replaceYes => '置き換える';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'ひとときを終えました';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return '$timeまでに変更しました';
  }

  @override
  String get widgetsTitle => 'ウィジェット';

  @override
  String widgetsBody(String name) {
    return 'ホーム画面に$nameがいます。画像はスマホが更新するときに変わるため、少し時間がかかることがあります。';
  }

  @override
  String get widgetAdd => 'ウィジェットを追加';

  @override
  String get widgetCustomize => 'ウィジェットをかざる';

  @override
  String get widgetLater => 'またあとで';

  @override
  String get widgetSmall => '小';

  @override
  String get widgetWide => '横長';

  @override
  String get widgetSize => 'サイズ';

  @override
  String get widgetColor => '色';

  @override
  String get widgetSignature => 'オリジナル';

  @override
  String get widgetMatchApp => 'アプリに合わせる';

  @override
  String get widgetMatchMoment => 'ひとときに合わせる';

  @override
  String get widgetOnHome => 'ホーム画面のウィジェット';

  @override
  String get widgetNew => '新しいウィジェット';

  @override
  String get widgetDesign => 'デザイン';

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
  String get widgetApplied => '保存しました。ウィジェットを描き直しています。';

  @override
  String get widgetAsked => '追加するかどうかスマホが確認しています。';

  @override
  String get widgetPlaced => 'ホーム画面に追加されました';

  @override
  String get widgetManual => '1. ホーム画面の空いている所を長押しします。\n2. 「ウィジェット」をタップしてMolyを探します。\n3. 好きな場所へドラッグします。\nデザインはここで選べます。';

  @override
  String get widgetManualIos => 'ウィジェットはここで選んだ見た目になります。一つだけ変えるには、長押ししてEdit Widgetをタップします。';

  @override
  String get widgetManualTitle => '自分で追加';

  @override
  String get widgetName => 'ニックネームを表示';

  @override
  String get widgetDays => '記念日を表示';

  @override
  String get widgetDaysBody => '横長ウィジェットに';

  @override
  String get widgetCalm => 'かざりを減らす';

  @override
  String get widgetHideBody => 'Molyのウィジェットはパートナーの代わりにハートを表示します。共有はいつもどおり続きます。';

  @override
  String widgetHint(String name) {
    return 'Molyを開かずに$nameが見えます。';
  }

  @override
  String get designPinkHeart => 'ピンクハート';

  @override
  String get designMoonlight => '月あかり';

  @override
  String get designBloom => '花ひらく';

  @override
  String get designPostcard => 'ポストカード';

  @override
  String get designSimple => 'シンプル';

  @override
  String get designWindowSeat => '窓辺';

  @override
  String get designLoveLetter => 'ラブレター';

  @override
  String get designStorybook => '絵本';

  @override
  String get designHeartLocket => 'ハートのロケット';

  @override
  String get designNightGarden => '夜の庭';

  @override
  String get personalizeTitle => '自分らしく';

  @override
  String get personalizeBody => '変わるのはこのスマホだけ。パートナーの見た目はそのままです。';

  @override
  String get personalizeHint => '色、部屋、ポストカードをこのスマホだけに。';

  @override
  String get personalizeOpen => 'かざる';

  @override
  String get previewHome => 'ホーム';

  @override
  String get previewPostcard => 'ポストカード';

  @override
  String get previewWidget => 'ウィジェット';

  @override
  String get themes => 'テーマ';

  @override
  String get themeBlush => 'ブラッシュ';

  @override
  String get themeLavender => 'ラベンダー';

  @override
  String get themeSage => 'セージ';

  @override
  String get themeMidnight => '真夜中';

  @override
  String get themePicnic => '桃のピクニック';

  @override
  String get themeCafe => '雨のカフェ';

  @override
  String get themeRose => 'バラの庭';

  @override
  String get themeStarglow => '星あかり';

  @override
  String get themeCherry => '桜';

  @override
  String get themeOcean => '海風';

  @override
  String get themeAutumn => '秋の手紙';

  @override
  String get themeWinter => '冬の光';

  @override
  String get frames => 'ポストカード';

  @override
  String get framePaper => '紙';

  @override
  String get frameHeart => 'ハート';

  @override
  String get framePearl => 'パール';

  @override
  String get frameRibbon => 'リボン';

  @override
  String get brightness => '明るさ';

  @override
  String get brightnessSystem => 'スマホに合わせる';

  @override
  String get brightnessLight => 'ライト';

  @override
  String get brightnessDark => 'ダーク';

  @override
  String get rooms => '背景';

  @override
  String get roomTheme => 'テーマの部屋';

  @override
  String get roomDay => '夜は月あかりの部屋';

  @override
  String get roomDayBody => 'このスマホの時計で午後7時から午前6時まで。';

  @override
  String get accent => '自分だけの色';

  @override
  String get accentNone => 'テーマの色';

  @override
  String get accentUnfit => 'この色はここでは読みにくくなります。もっと濃い色か薄い色をお試しください。';

  @override
  String get characters => 'キャラクター';

  @override
  String get charactersBody => '小さなあなた。パートナーにも見えます。';

  @override
  String get shortcuts => 'ショートカット';

  @override
  String get shortcutsBody => 'ホームの最初に並びます。ドラッグで並べ替え、左にスワイプで削除。';

  @override
  String get shortcutAdd => 'ショートカットを追加';

  @override
  String get shortcutChange => 'ショートカットを変更';

  @override
  String get shortcutRemove => '外す';

  @override
  String get shortcutPick => 'お気に入りを選ぶ';

  @override
  String shortcutPickBody(int count, int most) {
    return 'ホームの$mostか所中$count';
  }

  @override
  String get ownTitle => 'オリジナル';

  @override
  String get ownNew => '新規';

  @override
  String get ownPage => 'オリジナルのひととき';

  @override
  String get ownPictures => 'イラスト';

  @override
  String get ownEmoji => '絵文字';

  @override
  String get ownAnyEmoji => 'ほかの絵文字';

  @override
  String get ownHint => '料理中';

  @override
  String get ownMade => 'ホームに固定したり、並べ替えたりできます。';

  @override
  String get ownDeleteBody => 'ホームからも消えます。';

  @override
  String get ownEdit => 'ひとときを編集';

  @override
  String get usualLength => 'いつもの長さ';

  @override
  String get favoriteReply => 'お気に入りの返事';

  @override
  String get favoriteReplyNone => 'その時に合うもの';

  @override
  String get presets => 'マイスタイル';

  @override
  String presetsBody(int count, int limit) {
    return '$limit件中$count件を保存';
  }

  @override
  String get presetSave => 'このスタイルを保存';

  @override
  String get presetName => '名前';

  @override
  String get presetRename => '名前を変更';

  @override
  String get presetDelete => '削除';

  @override
  String presetOptions(String name) {
    return '$nameのオプション';
  }

  @override
  String presetLimit(int limit) {
    return '$limit件保存済みです。上のプランならもっと保存できます。';
  }

  @override
  String get presetReadOnly => '以前のプランのものです。使うことも削除もできます。';

  @override
  String get presetDeleteBody => '消えるのはこの保存スタイルだけです。Molyの見た目はそのままです。';

  @override
  String presetDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get schedule => 'タイムテーブル';

  @override
  String scheduleBody(int count) {
    return '決まった時刻に保存したスタイルへ切り替えます。最大$count件。';
  }

  @override
  String get scheduleActive => '今はタイムテーブルがスタイルを選んでいます。ここで適用した内容は、タイムテーブルが空になると表示されます。';

  @override
  String get scheduleAdd => '時刻を追加';

  @override
  String get scheduleNeedsPreset => '先にスタイルを保存してください';

  @override
  String get apply => '適用';

  @override
  String get applied => 'このスマホに保存しました';

  @override
  String get reset => 'リセット';

  @override
  String get resetTitle => 'Molyの見た目をリセットしますか？';

  @override
  String get resetBody => '色、部屋、ポストカード、ショートカットが最初に戻ります。保存したスタイルは残ります。';

  @override
  String includedIn(String plan) {
    return '$planに含まれます';
  }

  @override
  String lockedApply(String plan) {
    return 'このスタイルには$planのものが使われています。ここでは引き続き見られます。';
  }

  @override
  String get seePlans => 'プランを見る';

  @override
  String get plans => 'プラン';

  @override
  String get plansTitle => '二人に合うものを';

  @override
  String get plansBody => '二人をつなぐものはすべて、どちらも無料です。プランはかざり方を増やすだけです。';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'お支払いなし';

  @override
  String get planFreeBody => 'すべてのひととき、タイマー、返事、ペア、プライバシー。絵つきウィジェット2種類。';

  @override
  String get planMonthly => '月払い';

  @override
  String get planYearly => '年払い';

  @override
  String planInstead(String price, String before) {
    return '$price（1か月ずつ12回なら$before）';
  }

  @override
  String planSave(int percent) {
    return '$percent%お得';
  }

  @override
  String get planOnce => '一度だけの支払いでずっと';

  @override
  String planOncePrice(String price) {
    return '$price（一度だけ）';
  }

  @override
  String planPerMonth(String price) {
    return '月$price';
  }

  @override
  String planPerYear(String price) {
    return '年$price';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return 'ウィジェット$widgets種、テーマ$themes種、部屋$rooms種';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: 'おそろいの服$outfits種、', zero: '');
    String _temp1 = intl.Intl.pluralLogic(presets, locale: localeName, other: '保存スタイル$presets件');
    return 'ポストカード$frames種、$_temp0$_temp1';
  }

  @override
  String get planCustom => '自分だけの色とスタイルのタイムテーブル';

  @override
  String get planLifetime => 'Proのすべてをずっと';

  @override
  String get planCovers => '二人とも使えます';

  @override
  String planAll(String plan) {
    return '$planのすべて';
  }

  @override
  String planMoreThemes(int count) {
    return 'テーマをさらに$count種、それぞれに部屋つき';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return 'ポストカードをさらに$frames種と柄の服$outfits種';
  }

  @override
  String planMoreWidgets(int count) {
    return 'ウィジェットをさらに$count種';
  }

  @override
  String planMorePresets(int count) {
    return '保存スタイル最大$count件';
  }

  @override
  String get planNoSubscription => '一度の支払い、定期購入なし';

  @override
  String get planWidgets => 'ウィジェット';

  @override
  String get planCompare => 'くらべる';

  @override
  String get planCompareNote => 'LifetimeにはProのすべてが含まれます。';

  @override
  String get planRowMonth => '月の料金';

  @override
  String get planRowYear => '年の料金';

  @override
  String get planRowMoments => 'ひととき、返事、ペア';

  @override
  String get planRowWidgets => 'ウィジェット';

  @override
  String get planRowThemes => 'テーマと部屋';

  @override
  String get planRowFrames => 'ポストカード';

  @override
  String get planRowPresets => '保存スタイル';

  @override
  String get planHas => 'あり';

  @override
  String get planHasNot => 'なし';

  @override
  String get planOffShort => 'まだ販売していません。価格は変わることがあります。';

  @override
  String get planOpenPersonalize => '「かざる」で試す';

  @override
  String get planCurrent => 'あなたのプラン';

  @override
  String get planThroughPartner => 'パートナーのプランに含まれています';

  @override
  String get planPending => '購入はストアの確認待ちです。';

  @override
  String get planGrace => 'ストアで更新できませんでした。再試行の間もプランは使えます。';

  @override
  String planCanceled(String date) {
    return '更新されません。$dateまで使えます。';
  }

  @override
  String planUntil(String date) {
    return '$dateに更新されます。';
  }

  @override
  String get planEnded => 'プランは終了しました。選んだものは保存され、更新すると戻ります。';

  @override
  String planBuy(String plan) {
    return '$planにする';
  }

  @override
  String get planKeepFree => 'Freeのまま使う';

  @override
  String get planOff => 'まだ販売していません。「かざる」ですべての見た目を試せます。';

  @override
  String get planTest => 'テストショップです。本物のお金は使いません。';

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
  String get planRestore => '購入を復元';

  @override
  String get planRestored => '購入情報は最新です';

  @override
  String get planNothing => 'このアカウントの購入は見つかりません';

  @override
  String get planTerms => '定期購入は、次の支払いの1日前までにストアで解約するまで更新されます。購入はあなたのものです。ペアの間はパートナーも使えます。';

  @override
  String get planLifetimeNote => 'すでに定期購入中ですか？Lifetimeを買っても解約されません。ストアで解約してください。';

  @override
  String get planLifetimeRunning => '定期購入が続いています。Lifetimeでは解約されないので、ストアでも解約してください。';

  @override
  String get planNeedsAccount => 'プランがあなたのものになるよう、先にログインしてください';

  @override
  String get planTestTitle => 'テスト購入';

  @override
  String planTestBody(String plan) {
    return 'これはテストサーバーです。$planはお支払いなしで有効になります。';
  }

  @override
  String get planPrivacy => '購入の参照番号と終了日だけを保存し、支払い情報は保存しません。';

  @override
  String get settingsAppearance => '見た目とウィジェット';

  @override
  String get settingsAccessibility => '文字の大きさ、コントラスト、動きはスマホの設定に従います。Molyの色はどのテーマでも読みやすくなっています。';

  @override
  String get settingsLicences => 'ライセンス';

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get legalTerms => '利用規約';

  @override
  String get legalPrivacy => 'プライバシーポリシー';

  @override
  String legalVersion(String date) {
    return '$date版';
  }

  @override
  String get legalKeep => 'コピーを保存・共有';

  @override
  String get legalDraft => 'これは下書きです。二重かっこの中の情報はまだ入っていません。';

  @override
  String agreeTerms(int age, String terms) {
    return '私は$age歳以上で、$termsに同意します。';
  }

  @override
  String get agreeMissing => '続けるにはチェックを入れてください';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get language => '言語';

  @override
  String get legalEnglish => 'この文書は英語のみです。';

  @override
  String get guide => 'Molyの使い方';

  @override
  String get guideSkip => 'スキップ';

  @override
  String get guideNext => '次へ';

  @override
  String get guideHow => 'やり方を見る';

  @override
  String get guideOpen => 'ウィジェットを開く';

  @override
  String get guideShareBody => 'ワンタップで、今のあなたがパートナーに伝わります。';

  @override
  String get guideLove => 'ちょっと愛を送ろう';

  @override
  String get guideLoveBody => 'ハグ、キス、または「やあ」だけでも。';

  @override
  String get guideHold => '長押しする';

  @override
  String get guideHoldBody => 'ホーム画面の空いている所を。';

  @override
  String get guideEdit => '筆のマークをタップ';

  @override
  String get guideEditBody => 'iPhoneによってはEditと表示されます。';

  @override
  String get guideMenu => 'Add Widgetをタップ';

  @override
  String get guideMenuBody => 'いちばん上にあります。';

  @override
  String get guideFind => 'Molyを探す';

  @override
  String get guideFindBody => '名前を入力してタップします。';

  @override
  String get guideSize => 'サイズを選ぶ';

  @override
  String get guideSizeBody => 'スワイプしてAdd Widgetをタップ。';

  @override
  String get guideAdd => '「ウィジェットを追加」';

  @override
  String get guideAddBody => 'Molyのウィジェットのページで。';

  @override
  String get guideAsk => 'ホーム画面に追加';

  @override
  String get guideAskBody => 'スマホが一度だけ確認します。それで完了。';

  @override
  String get errorPlan => 'あなたのプランには含まれていません。';

  @override
  String get togetherFor => 'ふたりの時間：';

  @override
  String get togetherSinceToday => '今日からいっしょ';

  @override
  String get today => '今日';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count日');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count年');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days日';
  }

  @override
  String yearsShort(int years) {
    return '$years年';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years年$days日';
  }

  @override
  String get anniversaryAdd => '記念日を追加';

  @override
  String get anniversaryChange => '日付を変更';

  @override
  String get anniversaryToday => '記念日おめでとう';

  @override
  String get anniversaryTitle => '出会ったのはいつですか？';

  @override
  String anniversarySaved(String name) {
    return 'あなたと$nameに保存しました';
  }

  @override
  String get anniversaryRemoved => '記念日を削除しました';

  @override
  String get remove => '外す';

  @override
  String get save => '保存';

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
  String get errorLimit => 'ひとときは最長24時間です。';

  @override
  String get errorEnd => 'その時刻はもう過ぎています。';

  @override
  String get errorBillingOff => '購入はまだ利用できません。';

  @override
  String get errorPurchase => '購入を確認できませんでした。何も変わっていません。';

  @override
  String get widgetDescription => 'パートナーのキャラクターと共有したひととき。スマホの更新時に変わります。';

  @override
  String get widgetOpen => 'Molyを開く';

  @override
  String get hugSent => 'ハグを送りました';

  @override
  String get hiSent => 'あいさつしました';

  @override
  String sharedAt(String time) {
    return '$timeに共有';
  }

  @override
  String togetherDays(int days) {
    return 'いっしょに$days日';
  }

  @override
  String togetherYears(int years) {
    return 'いっしょに$years年';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return 'いっしょに$years年$days日';
  }

  @override
  String get agoAfter => '前';

  @override
  String get widgetAsChosen => 'Molyで選んだもの';

  @override
  String get widgetLook => '見た目';

  @override
  String get widgetLookBody => 'このウィジェットのデザインと色を選びます。';
}
