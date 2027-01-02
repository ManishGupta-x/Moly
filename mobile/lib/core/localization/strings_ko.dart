// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class StringsKo extends Strings {
  StringsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => '사랑이 담긴 작은 순간.';

  @override
  String get retry => '다시 시도';

  @override
  String get cancel => '취소';

  @override
  String get back => '뒤로';

  @override
  String get done => '완료';

  @override
  String get settings => '설정';

  @override
  String get signUpTitle => 'Moly 시작하기';

  @override
  String get signInTitle => '다시 만나 반가워요';

  @override
  String get emailLabel => '이메일 주소';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => '6자리 코드를 이메일로 보내 드려요.';

  @override
  String get emailHelpMore => '비밀번호는 필요 없어요.';

  @override
  String get clear => '지우기';

  @override
  String get emailInvalid => '이메일 주소가 아닌 것 같아요.';

  @override
  String get sendCode => '코드 보내기';

  @override
  String get codeTitle => '이메일을 확인하세요';

  @override
  String get codeHelp => '아래 주소로 보낸 6자리 코드를 입력하세요';

  @override
  String get codeMissing => '코드를 못 받았나요?';

  @override
  String get codeResend => '코드 다시 보내기';

  @override
  String get codeChangeEmail => '이메일 주소 변경';

  @override
  String get nameTitle => '이름이 뭐예요?';

  @override
  String get nameHelp => '상대가 Moly에서 보게 될\n이름을 정하세요.';

  @override
  String get nameLabel => '이름 또는 애칭';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => '나중에 바꿀 수 있어요.';

  @override
  String get nameSubmit => '계정 만들기';

  @override
  String stepOf(int step, int count) {
    return '$count 중 $step';
  }

  @override
  String get codeLabel => '인증 코드';

  @override
  String get codeSubmit => '이메일 인증';

  @override
  String get codeAgain => '새 코드 보내기';

  @override
  String get codeResent => '새 코드를 보내고 있어요';

  @override
  String get characterTitle => '작은 나';

  @override
  String get characterHint => '상대의 휴대폰에서 이렇게 보여요.';

  @override
  String get nicknameLabel => '애칭';

  @override
  String get nicknameMissing => '상대가 뭐라고 부르나요?';

  @override
  String get optionBase => '캐릭터';

  @override
  String get optionSkin => '피부';

  @override
  String get optionHairColor => '머리';

  @override
  String get optionOutfitColor => '옷';

  @override
  String get outfitSets => '무늬 있는 옷';

  @override
  String get outfitSetsBody => '테마와 어울려요. 입은 옷은 상대에게도 보여요.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $count 중 $number';
  }

  @override
  String get characterSave => '이게 나예요';

  @override
  String get pairTitle => '서로를 찾아요';

  @override
  String get pairBody => 'Moly는 둘만의 공간이에요. 연결하려면 둘 다 동의해야 해요.';

  @override
  String get pairCreate => '초대 만들기';

  @override
  String get pairHaveCode => '코드가 있어요';

  @override
  String get pairCodeLabel => '초대 코드';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => '연결';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending => '이 휴대폰에서 지난 연결이 끝났어요. 둘 다 끝나도록 온라인이 될 때까지 Moly를 켜 두세요.';

  @override
  String get needsPartnerTitle => '먼저 상대가 필요해요';

  @override
  String get inviteTitle => '소중한 사람 초대하기';

  @override
  String get inviteBody => '이 코드를 보내세요. 15분 동안 한 번만 쓸 수 있어요.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return '초대 코드 $code';
  }

  @override
  String get inviteShare => '코드 보내기';

  @override
  String inviteShareText(String code) {
    return '네 홈 화면에 둘 작은 나를 만들었어. Moly에서 연결할래? 내 코드는 $code';
  }

  @override
  String get inviteWaiting => '상대가 입력하기를 기다리는 중…';

  @override
  String get inviteCancel => '초대 취소';

  @override
  String get inviteClosedTitle => '끝난 초대예요';

  @override
  String get inviteClosedBody => '사용했거나 취소했거나 시간이 지났어요. 공유된 것은 없어요.';

  @override
  String get inviteFresh => '처음부터 다시';

  @override
  String confirmTitle(String name) {
    return '$name 님과 연결할까요?';
  }

  @override
  String get confirmBody => '캐릭터, 순간, 답장과 보낸 시간을 함께 봐요. 휴대폰을 보는 사람은 위젯도 볼 수 있어요.';

  @override
  String get confirmNoLocation => '위치도, 마지막 접속도 없음';

  @override
  String get confirmAnytime => '언제든 연결 해제';

  @override
  String get confirmYes => '연결하기';

  @override
  String get confirmNo => '거절';

  @override
  String confirmWaiting(String name) {
    return '동의했어요. $name 님을 기다리는 중…';
  }

  @override
  String get you => '나';

  @override
  String get togetherTitle => '이제 둘이에요!';

  @override
  String get togetherBody => '창가의 이 작은 자리는 이제 둘의 거예요.';

  @override
  String get togetherHello => '첫인사 보내기';

  @override
  String get statusAwake => '깨어 있어요';

  @override
  String get statusSleeping => '자는 중';

  @override
  String get statusBusy => '지금 바빠';

  @override
  String get statusMissingYou => '보고 싶어';

  @override
  String get statusFreeForCall => '통화 가능';

  @override
  String get statusUnknown => '순간을 공유 중';

  @override
  String get statusNone => '공유한 순간 없음';

  @override
  String get sayAwake => '일어났어!';

  @override
  String get saySleeping => '잘 자';

  @override
  String get sayBusy => '지금 바빠';

  @override
  String get sayMissingYou => '보고 싶어';

  @override
  String get sayFreeForCall => '통화할래?';

  @override
  String get sayOnMyWay => '가는 중이야!';

  @override
  String get sayTravelling => '여행 중이야';

  @override
  String get sayNeedHug => '안아 줘';

  @override
  String get sayLoveYou => '사랑해';

  @override
  String get sayEating => '밥 먹는 중';

  @override
  String get sayNone => '아직 순간이 없어요';

  @override
  String get sayHug => '너를 안아 줄게!';

  @override
  String get sayHi => '안녕!';

  @override
  String get sayKiss => '너에게 뽀뽀!';

  @override
  String get sayMissYouToo => '나도 보고 싶어!';

  @override
  String get sayFreeNow => '이제 시간 있어!';

  @override
  String get gestureMissYouToo => '나도 보고 싶어';

  @override
  String get gestureHug => '포옹';

  @override
  String get gestureHi => '안녕';

  @override
  String get gestureKiss => '뽀뽀';

  @override
  String get gestureFreeNow => '시간 있어';

  @override
  String get gestureBusyNow => '바빠';

  @override
  String get sendMissYouToo => '나도 보고 싶어';

  @override
  String get sendHug => '포옹 보내기';

  @override
  String get sendHi => '인사하기';

  @override
  String get sendKiss => '뽀뽀 보내기';

  @override
  String get sendFreeNow => '이제 시간 있어';

  @override
  String get sendBusyNow => '지금 바빠';

  @override
  String receivedMissYouToo(String name) {
    return '$name 님도 보고 싶대요';
  }

  @override
  String receivedHi(String name) {
    return '$name 님이 인사했어요';
  }

  @override
  String receivedHug(String name) {
    return '$name 님이 포옹을 보냈어요';
  }

  @override
  String receivedKiss(String name) {
    return '$name 님이 뽀뽀를 보냈어요';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name 님은 이제 시간이 있어요';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name 님은 지금 바빠요';
  }

  @override
  String receivedUnknown(String name) {
    return '$name 님이 당신을 생각해요';
  }

  @override
  String until(String time) {
    return '$time까지';
  }

  @override
  String lastUpdated(String time) {
    return '오프라인 · 마지막 업데이트 $time';
  }

  @override
  String sendLove(String name) {
    return '$name 님에게 사랑 보내기';
  }

  @override
  String fromPartner(String name) {
    return '$name 님이 보냄';
  }

  @override
  String sentTo(String name) {
    return '$name 님에게 보냈어요';
  }

  @override
  String get editCharacter => '내 캐릭터 수정';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count시간');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count분';
  }

  @override
  String get pausedBanner => '공유가 멈춰 있어요. 설정에서 다시 시작하세요.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => '이 휴대폰에서 숨기기';

  @override
  String get settingsPrivacy => '공유';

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
  String get settingsPause => '공유 멈추기';

  @override
  String get settingsPauseBody => '지금 공유한 것을 거두고 새 순간도 멈춰요. 상대에게는 캐릭터만 보여요.';

  @override
  String get settingsAccount => '계정';

  @override
  String disconnect(String name) {
    return '$name 님과 연결 해제';
  }

  @override
  String disconnectTitle(String name) {
    return '$name 님과 연결을 해제할까요?';
  }

  @override
  String get disconnectBody =>
      '둘 다 공유가 멈추고 공유한 순간은 삭제돼요. 상대 휴대폰에는 새로 고칠 때까지 마지막 그림이 보일 수 있어요. 다시 연결하려면 둘 다 새로 동의해야 해요.';

  @override
  String get disconnectYes => '연결 해제';

  @override
  String get logOut => '로그아웃';

  @override
  String get deleteAccount => '내 계정 삭제';

  @override
  String get deleteTitle => '계정을 삭제할까요?';

  @override
  String get deleteBody =>
      '둘의 연결이 바로 끝나고 모든 기기에서 로그아웃돼요. 7일 뒤에는 이메일 주소, 캐릭터와 나머지가 모두 지워져요.\n\n마음이 바뀌면 그 전에 다시 로그인하세요. 계정은 남아요. 연결은 다시 해야 해요.';

  @override
  String get deleteSendCode => '코드를 이메일로 받기';

  @override
  String get deleteCodeSent => '이메일로 코드를 보냈어요. 입력하면 계정이 삭제돼요.';

  @override
  String get deleteDone => '계정은 7일 뒤에 지워져요. 그대로 두려면 그 전에 로그인하세요.';

  @override
  String get deleteCancelled => '다시 만나 반가워요! 계정은 그대로예요.';

  @override
  String get errorOffline => '오프라인인 것 같아요. 잠시 후 다시 시도하세요.';

  @override
  String get errorNotSent => '공유하지 못했어요. 아무것도 보내지 않았으니 다시 시도하세요.';

  @override
  String get errorCode => '코드가 틀렸거나 시간이 지났어요.';

  @override
  String get errorTooMany => '너무 여러 번 시도했어요. 몇 분만 기다려 주세요.';

  @override
  String get errorSlow => '평소보다 오래 걸려요. 이메일을 확인하세요';

  @override
  String get errorMail => '이메일을 보내지 못했어요. 잠시 후 다시 시도하세요.';

  @override
  String get errorInviteClosed => '더는 쓸 수 없는 코드예요. 새 코드를 받으세요.';

  @override
  String get errorOwnInvite => '내 코드예요. 상대에게 보내세요.';

  @override
  String get errorAlreadyPaired => '둘 중 한 명이 이미 다른 사람과 연결돼 있어요.';

  @override
  String get errorPaused => '공유가 멈춰 있어요. 먼저 설정에서 다시 시작하세요.';

  @override
  String get errorMomentPassed => '이미 지나간 순간이에요.';

  @override
  String get errorStatusChanged => '다른 휴대폰에서 순간이 바뀌었어요. 확인하고 다시 시도하세요.';

  @override
  String get errorOther => '문제가 생겼어요. 다시 시도하세요.';

  @override
  String get welcomeTitle => '멀리 있어도,\n조금 더 가까이.';

  @override
  String get welcomeBody => '조용한 “보고 싶어”를 상대의 홈 화면으로 바로 보내세요.';

  @override
  String get welcomeGuest => '게스트로 둘러보기';

  @override
  String get welcomeStart => '계정 만들기';

  @override
  String get welcomeHaveAccount => '이미 계정이 있나요?';

  @override
  String get welcomeSignIn => '로그인';

  @override
  String get tabHome => '홈';

  @override
  String get tabWidgets => '위젯';

  @override
  String get tabPersonalize => '꾸미기';

  @override
  String previewPartner(String name) {
    return '$name, 미리보기 속 상대';
  }

  @override
  String previewWith(String name) {
    return '$name 님과 미리보기';
  }

  @override
  String get previewNote => '아무것도 전송되지 않아요.';

  @override
  String get previewNext => '다른 것 보기';

  @override
  String get previewConnect => '상대와 연결하기';

  @override
  String get previewOnly => '미리보기 전용 · 전송 안 됨';

  @override
  String get previewReset => '미리보기 초기화';

  @override
  String get previewExit => '미리보기 나가기';

  @override
  String get previewSettings => '미리보기';

  @override
  String get previewHelp => '계정 없이 둘러보는 중이에요. 해 본 것은 이 휴대폰에만 남아요.';

  @override
  String get previewContinue => '계속 둘러보기';

  @override
  String get needsPartnerBody => '여기부터는 둘이 필요해요. 소중한 사람을 초대하면 순간과 포옹이 서로의 휴대폰에 닿아요.';

  @override
  String get needsAccountTitle => '이제 진짜로 시작할까요?';

  @override
  String get needsAccountBody => '계정을 만들거나 로그인한 뒤 소중한 사람을 초대하세요. 미리보기 내용은 전송되지 않아요.';

  @override
  String get explore => '먼저 둘러보기';

  @override
  String get keepLookTitle => '미리보기 모습을 그대로 둘까요?';

  @override
  String get keepLookBody => '둘러보면서 색과 방을 골랐어요. 이 계정에도 쓸까요?';

  @override
  String get keepLookYes => '그대로 두기';

  @override
  String get keepLookNo => '새로 시작';

  @override
  String get statusInMeeting => '회의 중';

  @override
  String get statusStudying => '공부 중';

  @override
  String get statusFocusing => '집중하는 중';

  @override
  String get statusOnMyWay => '가는 중';

  @override
  String get statusTravelling => '여행 중';

  @override
  String get statusTakingBreak => '쉬는 중';

  @override
  String get statusNeedHug => '안아 줘';

  @override
  String get statusThinkingOfYou => '네 생각 중';

  @override
  String get statusLoveYou => '사랑해';

  @override
  String get statusEating => '식사 중';

  @override
  String get statusWorkingOut => '운동 중';

  @override
  String get statusWatching => '드라마 보는 중';

  @override
  String get statusGaming => '게임 중';

  @override
  String get statusUnwell => '몸이 안 좋아';

  @override
  String get agoNow => '방금';

  @override
  String agoSeconds(int count) {
    return '$count초 전';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count분 전');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count시간 전');
    return '$_temp0';
  }

  @override
  String get agoYesterday => '어제';

  @override
  String agoSecondsSpoken(int count) {
    return '$count초 전';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count분 전');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count시간 전');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return '$time 남음';
  }

  @override
  String tomorrowAt(String time) {
    return '내일 $time';
  }

  @override
  String get momentsTitle => '순간';

  @override
  String get groupTogether => '함께';

  @override
  String get groupFocus => '집중';

  @override
  String get groupDaily => '매일';

  @override
  String get yourMoment => '내 순간';

  @override
  String get shareMoment => '순간 공유하기';

  @override
  String get firstMoment => '첫 순간 공유하기';

  @override
  String get seeAll => '모두 보기';

  @override
  String get shareMissingYou => '보고 싶어';

  @override
  String get shareFreeForCall => '통화할래?';

  @override
  String get shareSleeping => '잘 자';

  @override
  String get shareWatching => '드라마';

  @override
  String get shareUnwell => '아파';

  @override
  String get nothingYet => '아직 순간이 없어요';

  @override
  String minutesShort(int count) {
    return '$count분';
  }

  @override
  String hoursShort(int count) {
    return '$count시간';
  }

  @override
  String get howLong => '얼마 동안?';

  @override
  String get untilWhen => '몇 시까지?';

  @override
  String get custom => '직접 설정';

  @override
  String get customMinutes => '분, 5에서 1440까지';

  @override
  String visibleTo(String time, String name) {
    return '$time까지 · $name 님에게 보여요';
  }

  @override
  String get share => '공유';

  @override
  String addMinutes(int count) {
    return '+$count분';
  }

  @override
  String get changeEnd => '끝나는 시간 변경';

  @override
  String get endNow => '지금 끝내기';

  @override
  String replaceTitle(String moment) {
    return '“$moment”을(를) 바꿀까요?';
  }

  @override
  String replaceBody(String name, String next) {
    return '한 번에 한 순간만 공유할 수 있어요. $name 님은 대신 “$next”을(를) 보게 돼요.';
  }

  @override
  String get replaceYes => '바꾸기';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => '순간이 끝났어요';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return '이제 $time까지';
  }

  @override
  String get widgetsTitle => '위젯';

  @override
  String widgetsBody(String name) {
    return '홈 화면에 $name 님이 있어요. 그림은 휴대폰이 새로 고칠 때 바뀌어서 조금 걸릴 수 있어요.';
  }

  @override
  String get widgetAdd => '위젯 추가';

  @override
  String get widgetCustomize => '위젯 꾸미기';

  @override
  String get widgetLater => '나중에';

  @override
  String get widgetSmall => '작게';

  @override
  String get widgetWide => '넓게';

  @override
  String get widgetSize => '크기';

  @override
  String get widgetColor => '색';

  @override
  String get widgetSignature => '원래 색';

  @override
  String get widgetMatchApp => '앱과 같게';

  @override
  String get widgetMatchMoment => '순간에 맞게';

  @override
  String get widgetOnHome => '내 홈 화면';

  @override
  String get widgetNew => '새 위젯';

  @override
  String get widgetDesign => '디자인';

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
  String get widgetApplied => '저장했어요. 위젯을 다시 그리고 있어요.';

  @override
  String get widgetAsked => '휴대폰이 추가할지 묻고 있어요.';

  @override
  String get widgetPlaced => '홈 화면에 추가됐어요';

  @override
  String get widgetManual =>
      '1. 홈 화면의 빈 곳을 길게 누르세요.\n2. ‘위젯’을 누르고 Moly를 찾으세요.\n3. 원하는 곳으로 위젯을 끌어다 놓으세요.\n그다음 여기서 디자인을 고르세요.';

  @override
  String get widgetManualIos => '위젯은 여기서 고른 모습으로 보여요. 하나만 바꾸려면 길게 누르고 Edit Widget을 누르세요.';

  @override
  String get widgetManualTitle => '직접 추가하기';

  @override
  String get widgetName => '애칭 표시';

  @override
  String get widgetDays => '기념일 표시';

  @override
  String get widgetDaysBody => '넓은 위젯에';

  @override
  String get widgetCalm => '장식 줄이기';

  @override
  String get widgetHideBody => '모든 Moly 위젯이 상대 대신 하트를 보여 줘요. 공유는 평소처럼 계속돼요.';

  @override
  String widgetHint(String name) {
    return 'Moly를 열지 않고 $name 님을 보세요.';
  }

  @override
  String get designPinkHeart => '분홍 하트';

  @override
  String get designMoonlight => '달빛';

  @override
  String get designBloom => '꽃';

  @override
  String get designPostcard => '엽서';

  @override
  String get designSimple => '심플';

  @override
  String get designWindowSeat => '창가';

  @override
  String get designLoveLetter => '러브레터';

  @override
  String get designStorybook => '동화책';

  @override
  String get designHeartLocket => '하트 로켓';

  @override
  String get designNightGarden => '밤의 정원';

  @override
  String get personalizeTitle => '내 취향대로';

  @override
  String get personalizeBody => '이 휴대폰만 바뀌어요. 상대의 모습은 그대로예요.';

  @override
  String get personalizeHint => '색, 방, 엽서를 이 휴대폰에서만.';

  @override
  String get personalizeOpen => '꾸미기';

  @override
  String get previewHome => '홈';

  @override
  String get previewPostcard => '엽서';

  @override
  String get previewWidget => '위젯';

  @override
  String get themes => '테마';

  @override
  String get themeBlush => '블러시';

  @override
  String get themeLavender => '라벤더';

  @override
  String get themeSage => '세이지';

  @override
  String get themeMidnight => '한밤중';

  @override
  String get themePicnic => '복숭아 소풍';

  @override
  String get themeCafe => '비 오는 카페';

  @override
  String get themeRose => '장미 정원';

  @override
  String get themeStarglow => '별빛';

  @override
  String get themeCherry => '벚꽃';

  @override
  String get themeOcean => '바닷바람';

  @override
  String get themeAutumn => '가을 편지';

  @override
  String get themeWinter => '겨울 빛';

  @override
  String get frames => '엽서';

  @override
  String get framePaper => '종이';

  @override
  String get frameHeart => '하트';

  @override
  String get framePearl => '진주';

  @override
  String get frameRibbon => '리본';

  @override
  String get brightness => '밝게, 어둡게';

  @override
  String get brightnessSystem => '휴대폰과 같게';

  @override
  String get brightnessLight => '밝게';

  @override
  String get brightnessDark => '어둡게';

  @override
  String get rooms => '배경';

  @override
  String get roomTheme => '테마의 방';

  @override
  String get roomDay => '저녁에는 달빛 방';

  @override
  String get roomDayBody => '이 휴대폰 시계로 오후 7시부터 오전 6시까지.';

  @override
  String get accent => '나만의 색';

  @override
  String get accentNone => '테마 색';

  @override
  String get accentUnfit => '이 색은 여기서 읽기 어려워요. 더 진하거나 연한 색을 골라 보세요.';

  @override
  String get characters => '캐릭터';

  @override
  String get charactersBody => '작은 나예요. 상대에게도 보여요.';

  @override
  String get shortcuts => '바로가기';

  @override
  String get shortcutsBody => '홈에서 맨 앞에 나와요. 끌어서 순서를 바꾸고, 왼쪽으로 밀어 빼세요.';

  @override
  String get shortcutAdd => '바로가기 추가';

  @override
  String get shortcutChange => '바로가기 변경';

  @override
  String get shortcutRemove => '빼기';

  @override
  String get shortcutPick => '좋아하는 것을 고르세요';

  @override
  String shortcutPickBody(int count, int most) {
    return '홈 자리 $most개 중 $count개';
  }

  @override
  String get ownTitle => '나만의 순간';

  @override
  String get ownNew => '새로 만들기';

  @override
  String get ownPage => '나만의 순간';

  @override
  String get ownPictures => '그림';

  @override
  String get ownEmoji => '이모지';

  @override
  String get ownAnyEmoji => '다른 이모지';

  @override
  String get ownHint => '요리 중';

  @override
  String get ownMade => '홈에 고정하거나 순서를 바꿀 수 있어요.';

  @override
  String get ownDeleteBody => '홈에서도 사라져요.';

  @override
  String get ownEdit => '순간 편집';

  @override
  String get usualLength => '평소 길이';

  @override
  String get favoriteReply => '자주 쓰는 답장';

  @override
  String get favoriteReplyNone => '그때그때 맞는 것';

  @override
  String get presets => '내 스타일';

  @override
  String presetsBody(int count, int limit) {
    return '$limit개 중 $count개 저장됨';
  }

  @override
  String get presetSave => '이 스타일 저장';

  @override
  String get presetName => '이름';

  @override
  String get presetRename => '이름 바꾸기';

  @override
  String get presetDelete => '삭제';

  @override
  String presetOptions(String name) {
    return '$name 옵션';
  }

  @override
  String presetLimit(int limit) {
    return '$limit개를 저장했어요. 더 큰 요금제에는 자리가 더 많아요.';
  }

  @override
  String get presetReadOnly => '이전 요금제에서 남은 거예요. 쓰거나 삭제할 수 있어요.';

  @override
  String get presetDeleteBody => '저장한 이 스타일만 사라져요. Moly는 지금 모습 그대로예요.';

  @override
  String presetDeleteTitle(String name) {
    return '“$name”을(를) 삭제할까요?';
  }

  @override
  String get schedule => '시간표';

  @override
  String scheduleBody(int count) {
    return '정한 시간에 저장한 스타일로 바뀌어요. 최대 $count개.';
  }

  @override
  String get scheduleActive => '지금은 시간표가 스타일을 고르고 있어요. 여기서 적용한 것은 시간표가 비면 보여요.';

  @override
  String get scheduleAdd => '시간 추가';

  @override
  String get scheduleNeedsPreset => '먼저 스타일을 저장하세요';

  @override
  String get apply => '적용';

  @override
  String get applied => '이 휴대폰에 저장했어요';

  @override
  String get reset => '초기화';

  @override
  String get resetTitle => 'Moly 모습을 초기화할까요?';

  @override
  String get resetBody => '색, 방, 엽서, 바로가기가 처음으로 돌아가요. 저장한 스타일은 남아요.';

  @override
  String includedIn(String plan) {
    return '$plan에 포함';
  }

  @override
  String lockedApply(String plan) {
    return '이 스타일에는 $plan의 것이 들어 있어요. 여기서는 계속 볼 수 있어요.';
  }

  @override
  String get seePlans => '요금제 보기';

  @override
  String get plans => '요금제';

  @override
  String get plansTitle => '둘에게 맞는 것을 고르세요';

  @override
  String get plansBody => '둘을 이어 주는 것은 모두 둘 다 무료예요. 요금제는 꾸미는 방법만 늘려 줘요.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => '낼 돈 없음';

  @override
  String get planFreeBody => '모든 순간, 타이머, 답장, 연결과 개인정보 보호. 그림 위젯 두 가지.';

  @override
  String get planMonthly => '월간';

  @override
  String get planYearly => '연간';

  @override
  String planInstead(String price, String before) {
    return '$price, 한 달씩 열두 번이면 $before';
  }

  @override
  String planSave(int percent) {
    return '$percent% 절약';
  }

  @override
  String get planOnce => '한 번 내고 계속 쓰기';

  @override
  String planOncePrice(String price) {
    return '$price 한 번';
  }

  @override
  String planPerMonth(String price) {
    return '한 달 $price';
  }

  @override
  String planPerYear(String price) {
    return '1년 $price';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '위젯 디자인 $widgets개, 테마 $themes개, 방 $rooms개';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '어울리는 옷 $outfits벌, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(presets, locale: localeName, other: '저장 스타일 $presets개');
    return '엽서 $frames개, $_temp0$_temp1';
  }

  @override
  String get planCustom => '나만의 색과 스타일 시간표';

  @override
  String get planLifetime => 'Pro의 모든 것을 계속';

  @override
  String get planCovers => '둘 다 쓸 수 있어요';

  @override
  String planAll(String plan) {
    return '$plan의 모든 것';
  }

  @override
  String planMoreThemes(int count) {
    return '테마 $count개 더, 저마다 방이 있어요';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '엽서 $frames개 더, 무늬 옷 $outfits벌';
  }

  @override
  String planMoreWidgets(int count) {
    return '위젯 디자인 $count개 더';
  }

  @override
  String planMorePresets(int count) {
    return '저장 스타일 최대 $count개';
  }

  @override
  String get planNoSubscription => '한 번 결제, 구독 없음';

  @override
  String get planWidgets => '위젯 디자인';

  @override
  String get planCompare => '나란히 보기';

  @override
  String get planCompareNote => 'Lifetime에는 Pro의 모든 것이 있어요.';

  @override
  String get planRowMonth => '월 가격';

  @override
  String get planRowYear => '연 가격';

  @override
  String get planRowMoments => '순간, 답장, 연결';

  @override
  String get planRowWidgets => '위젯 디자인';

  @override
  String get planRowThemes => '테마와 방';

  @override
  String get planRowFrames => '엽서';

  @override
  String get planRowPresets => '저장 스타일';

  @override
  String get planHas => '있음';

  @override
  String get planHasNot => '없음';

  @override
  String get planOffShort => '아직 판매하지 않아요. 가격은 바뀔 수 있어요.';

  @override
  String get planOpenPersonalize => '꾸미기에서 써 보기';

  @override
  String get planCurrent => '내 요금제';

  @override
  String get planThroughPartner => '상대의 요금제에 포함';

  @override
  String get planPending => '구매가 스토어를 기다리고 있어요.';

  @override
  String get planGrace => '스토어에서 갱신하지 못했어요. 다시 시도하는 동안 요금제는 계속돼요.';

  @override
  String planCanceled(String date) {
    return '갱신되지 않아요. $date까지 쓸 수 있어요.';
  }

  @override
  String planUntil(String date) {
    return '$date에 갱신돼요.';
  }

  @override
  String get planEnded => '요금제가 끝났어요. 고른 것은 저장돼 있고 갱신하면 돌아와요.';

  @override
  String planBuy(String plan) {
    return '$plan 시작하기';
  }

  @override
  String get planKeepFree => 'Free 계속 쓰기';

  @override
  String get planOff => '아직 판매하지 않아요. 꾸미기에서 모든 모습을 미리 써 볼 수 있어요.';

  @override
  String get planTest => '테스트 상점이에요. 진짜 돈이 아니에요.';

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
  String get planRestore => '구매 복원';

  @override
  String get planRestored => '구매 정보가 최신이에요';

  @override
  String get planNothing => '이 계정의 구매가 없어요';

  @override
  String get planTerms => '구독은 다음 결제 하루 전까지 스토어에서 해지하지 않으면 갱신돼요. 구매는 내 것이에요. 연결된 동안 상대도 함께 써요.';

  @override
  String get planLifetimeNote => '이미 구독 중인가요? Lifetime을 사도 구독은 해지되지 않아요. 스토어에서 끝내 주세요.';

  @override
  String get planLifetimeRunning => '진행 중인 구독이 있어요. Lifetime은 구독을 해지하지 않으니 스토어에서도 끝내 주세요.';

  @override
  String get planNeedsAccount => '요금제가 내 것이 되도록 먼저 로그인하세요';

  @override
  String get planTestTitle => '테스트 구매';

  @override
  String planTestBody(String plan) {
    return '테스트 서버예요. 결제 없이 $plan이(가) 켜져요.';
  }

  @override
  String get planPrivacy => '구매 참조 번호와 종료일만 보관하고, 결제 정보는 보관하지 않아요.';

  @override
  String get settingsAppearance => '모습과 위젯';

  @override
  String get settingsAccessibility => '글자 크기, 대비, 움직임은 휴대폰 설정을 따라요. Moly의 색은 모든 테마에서 읽기 쉬워요.';

  @override
  String get settingsLicences => '라이선스';

  @override
  String settingsVersion(String version) {
    return '버전 $version';
  }

  @override
  String get legalTerms => '이용약관';

  @override
  String get legalPrivacy => '개인정보 처리방침';

  @override
  String legalVersion(String date) {
    return '$date 버전';
  }

  @override
  String get legalKeep => '사본 저장 또는 공유';

  @override
  String get legalDraft => '초안이에요. 이중 괄호 안의 내용은 아직 비어 있어요.';

  @override
  String agreeTerms(int age, String terms) {
    return '만 $age세 이상이며 $terms에 동의해요.';
  }

  @override
  String get agreeMissing => '계속하려면 네모 칸에 체크하세요';

  @override
  String get settingsAbout => '정보';

  @override
  String get language => '언어';

  @override
  String get legalEnglish => '이 글은 영어로만 되어 있어요.';

  @override
  String get guide => 'Moly 사용법';

  @override
  String get guideSkip => '건너뛰기';

  @override
  String get guideNext => '다음';

  @override
  String get guideHow => '방법 보기';

  @override
  String get guideOpen => '위젯 열기';

  @override
  String get guideShareBody => '한 번만 누르면 상대가 내 상태를 알 수 있어요.';

  @override
  String get guideLove => '사랑을 조금 보내요';

  @override
  String get guideLoveBody => '포옹, 뽀뽀, 아니면 그냥 안녕.';

  @override
  String get guideHold => '길게 누르기';

  @override
  String get guideHoldBody => '홈 화면의 빈 곳을요.';

  @override
  String get guideEdit => '붓 모양 누르기';

  @override
  String get guideEditBody => '어떤 iPhone에는 Edit라고 되어 있어요.';

  @override
  String get guideMenu => 'Add Widget 누르기';

  @override
  String get guideMenuBody => '맨 위에 있어요.';

  @override
  String get guideFind => 'Moly 찾기';

  @override
  String get guideFindBody => '이름을 입력하고 누르세요.';

  @override
  String get guideSize => '크기 고르기';

  @override
  String get guideSizeBody => '옆으로 밀고 Add Widget을 누르세요.';

  @override
  String get guideAdd => '‘위젯 추가’ 누르기';

  @override
  String get guideAddBody => 'Moly의 위젯 페이지에서요.';

  @override
  String get guideAsk => '홈 화면에 추가';

  @override
  String get guideAskBody => '휴대폰이 한 번만 물어봐요. 그게 다예요.';

  @override
  String get errorPlan => '내 요금제에 없어요.';

  @override
  String get togetherFor => '함께한 시간';

  @override
  String get togetherSinceToday => '오늘부터 함께';

  @override
  String get today => '오늘';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count일');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count년');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days일';
  }

  @override
  String yearsShort(int years) {
    return '$years년';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years년 $days일';
  }

  @override
  String get anniversaryAdd => '기념일 추가';

  @override
  String get anniversaryChange => '날짜 변경';

  @override
  String get anniversaryToday => '기념일 축하해요';

  @override
  String get anniversaryTitle => '언제 만났나요?';

  @override
  String anniversarySaved(String name) {
    return '나와 $name 님에게 저장했어요';
  }

  @override
  String get anniversaryRemoved => '기념일을 지웠어요';

  @override
  String get remove => '빼기';

  @override
  String get save => '저장';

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
  String get errorLimit => '한 순간은 최대 24시간이에요.';

  @override
  String get errorEnd => '이미 지난 시간이에요.';

  @override
  String get errorBillingOff => '구매는 아직 켜져 있지 않아요.';

  @override
  String get errorPurchase => '구매를 확인하지 못했어요. 바뀐 것은 없어요.';

  @override
  String get widgetDescription => '상대의 캐릭터와 공유한 순간이에요. 휴대폰이 새로 고칠 때 바뀌어요.';

  @override
  String get widgetOpen => 'Moly 열기';

  @override
  String get hugSent => '포옹을 보냈어요';

  @override
  String get hiSent => '인사했어요';

  @override
  String sharedAt(String time) {
    return '$time에 공유';
  }

  @override
  String togetherDays(int days) {
    return '함께한 지 $days일';
  }

  @override
  String togetherYears(int years) {
    return '함께한 지 $years년';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '함께한 지 $years년 $days일';
  }

  @override
  String get agoAfter => ' 전';

  @override
  String get widgetAsChosen => 'Moly에서 고른 대로';

  @override
  String get widgetLook => '모습';

  @override
  String get widgetLookBody => '이 위젯의 디자인과 색을 고르세요.';
}
