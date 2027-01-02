// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class StringsZh extends Strings {
  StringsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => '爱的小小瞬间。';

  @override
  String get retry => '重试';

  @override
  String get cancel => '取消';

  @override
  String get back => '返回';

  @override
  String get done => '完成';

  @override
  String get settings => '设置';

  @override
  String get signUpTitle => '加入 Moly';

  @override
  String get signInTitle => '欢迎回来';

  @override
  String get emailLabel => '邮箱地址';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => '我们会发送一个 6 位验证码。';

  @override
  String get emailHelpMore => '不需要密码。';

  @override
  String get clear => '清除';

  @override
  String get emailInvalid => '这不像是邮箱地址。';

  @override
  String get sendCode => '发送验证码';

  @override
  String get codeTitle => '查看你的邮箱';

  @override
  String get codeHelp => '请输入发送到以下邮箱的 6 位验证码';

  @override
  String get codeMissing => '没收到验证码？';

  @override
  String get codeResend => '重新发送';

  @override
  String get codeChangeEmail => '更换邮箱';

  @override
  String get nameTitle => '你叫什么名字？';

  @override
  String get nameHelp => '选一个另一半会在\nMoly 上看到的名字。';

  @override
  String get nameLabel => '名字或昵称';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => '以后可以修改。';

  @override
  String get nameSubmit => '创建账号';

  @override
  String stepOf(int step, int count) {
    return '第 $step 步，共 $count 步';
  }

  @override
  String get codeLabel => '验证码';

  @override
  String get codeSubmit => '验证邮箱';

  @override
  String get codeAgain => '发送新验证码';

  @override
  String get codeResent => '新验证码正在路上';

  @override
  String get characterTitle => '小小的你';

  @override
  String get characterHint => '在对方手机上，你就是这个样子。';

  @override
  String get nicknameLabel => '昵称';

  @override
  String get nicknameMissing => '另一半怎么叫你？';

  @override
  String get optionBase => '角色';

  @override
  String get optionSkin => '肤色';

  @override
  String get optionHairColor => '头发';

  @override
  String get optionOutfitColor => '服装';

  @override
  String get outfitSets => '花纹服装';

  @override
  String get outfitSetsBody => '与主题相配。另一半能看到你的穿着。';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number，共 $count';
  }

  @override
  String get characterSave => '就是我';

  @override
  String get pairTitle => '找到彼此';

  @override
  String get pairBody => 'Moly 只属于你们两个。配对需要双方都同意。';

  @override
  String get pairCreate => '创建邀请';

  @override
  String get pairHaveCode => '我有邀请码';

  @override
  String get pairCodeLabel => '邀请码';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => '加入';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending => '此手机上的配对已结束。联网前请保持 Moly 打开，这样双方都会结束。';

  @override
  String get needsPartnerTitle => '先要有另一半';

  @override
  String get inviteTitle => '邀请你的那个人';

  @override
  String get inviteBody => '分享这个码。只能用一次，15 分钟内有效。';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return '邀请码 $code';
  }

  @override
  String get inviteShare => '分享邀请码';

  @override
  String inviteShareText(String code) {
    return '我为你的主屏幕做了一个小小的我。来 Moly 配对吧？我的邀请码是 $code';
  }

  @override
  String get inviteWaiting => '等待对方输入…';

  @override
  String get inviteCancel => '取消邀请';

  @override
  String get inviteClosedTitle => '此邀请已关闭';

  @override
  String get inviteClosedBody => '已被使用、取消或过期。没有分享任何内容。';

  @override
  String get inviteFresh => '重新开始';

  @override
  String confirmTitle(String name) {
    return '与 $name 配对？';
  }

  @override
  String get confirmBody => '你们会分享角色、瞬间、回应以及发送时间。看到手机的人也可能看到小组件。';

  @override
  String get confirmNoLocation => '没有定位，没有“最后上线”';

  @override
  String get confirmAnytime => '随时可以解除';

  @override
  String get confirmYes => '确认配对';

  @override
  String get confirmNo => '拒绝';

  @override
  String confirmWaiting(String name) {
    return '你已同意，等待 $name…';
  }

  @override
  String get you => '你';

  @override
  String get togetherTitle => '现在是你们两个了！';

  @override
  String get togetherBody => '窗边的小角落，现在属于你们。';

  @override
  String get togetherHello => '送出第一声问候';

  @override
  String get statusAwake => '醒着';

  @override
  String get statusSleeping => '睡觉中';

  @override
  String get statusBusy => '正在忙';

  @override
  String get statusMissingYou => '想你';

  @override
  String get statusFreeForCall => '可以通话';

  @override
  String get statusUnknown => '分享了一个瞬间';

  @override
  String get statusNone => '还没有分享瞬间';

  @override
  String get sayAwake => '我醒啦！';

  @override
  String get saySleeping => '晚安';

  @override
  String get sayBusy => '正在忙';

  @override
  String get sayMissingYou => '我想你';

  @override
  String get sayFreeForCall => '能通话吗？';

  @override
  String get sayOnMyWay => '在路上啦！';

  @override
  String get sayTravelling => '我在旅行';

  @override
  String get sayNeedHug => '想要抱抱';

  @override
  String get sayLoveYou => '我爱你';

  @override
  String get sayEating => '在吃饭';

  @override
  String get sayNone => '还没有瞬间';

  @override
  String get sayHug => '给你一个抱抱！';

  @override
  String get sayHi => '嗨！';

  @override
  String get sayKiss => '给你一个吻！';

  @override
  String get sayMissYouToo => '我也想你！';

  @override
  String get sayFreeNow => '我有空啦！';

  @override
  String get gestureMissYouToo => '我也想你';

  @override
  String get gestureHug => '抱抱';

  @override
  String get gestureHi => '嗨';

  @override
  String get gestureKiss => '亲亲';

  @override
  String get gestureFreeNow => '有空';

  @override
  String get gestureBusyNow => '在忙';

  @override
  String get sendMissYouToo => '我也想你';

  @override
  String get sendHug => '送个抱抱';

  @override
  String get sendHi => '打个招呼';

  @override
  String get sendKiss => '送个亲亲';

  @override
  String get sendFreeNow => '我有空了';

  @override
  String get sendBusyNow => '正在忙';

  @override
  String receivedMissYouToo(String name) {
    return '$name 也想你';
  }

  @override
  String receivedHi(String name) {
    return '$name 向你问好';
  }

  @override
  String receivedHug(String name) {
    return '$name 抱了抱你';
  }

  @override
  String receivedKiss(String name) {
    return '$name 亲了亲你';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name 有空了';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name 正在忙';
  }

  @override
  String receivedUnknown(String name) {
    return '$name 在想你';
  }

  @override
  String until(String time) {
    return '到 $time';
  }

  @override
  String lastUpdated(String time) {
    return '离线 · 更新于 $time';
  }

  @override
  String sendLove(String name) {
    return '给 $name 一点爱';
  }

  @override
  String fromPartner(String name) {
    return '来自 $name';
  }

  @override
  String sentTo(String name) {
    return '已发送给 $name';
  }

  @override
  String get editCharacter => '编辑我的角色';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 小时');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count 分钟';
  }

  @override
  String get pausedBanner => '分享已暂停，可在设置中恢复。';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => '在此手机上隐藏';

  @override
  String get settingsPrivacy => '分享';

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
  String get settingsPause => '暂停分享';

  @override
  String get settingsPauseBody => '收回正在分享的内容，并停止新的瞬间。另一半只会看到你的角色。';

  @override
  String get settingsAccount => '账号';

  @override
  String disconnect(String name) {
    return '与 $name 解除配对';
  }

  @override
  String disconnectTitle(String name) {
    return '与 $name 解除配对？';
  }

  @override
  String get disconnectBody => '双方都会停止分享，已分享的瞬间会被删除。对方手机在刷新前可能仍显示最后的画面。再次配对需要双方重新同意。';

  @override
  String get disconnectYes => '解除配对';

  @override
  String get logOut => '退出登录';

  @override
  String get deleteAccount => '删除我的账号';

  @override
  String get deleteTitle => '删除你的账号？';

  @override
  String get deleteBody => '你们的配对会立即结束，你也会在所有设备上退出登录。7 天后，你的邮箱、角色和其他一切都会被清除。\n\n改变主意了？在那之前重新登录，账号就会保留，但需要重新配对。';

  @override
  String get deleteSendCode => '给我发验证码';

  @override
  String get deleteCodeSent => '我们已向你的邮箱发送验证码。输入后即可删除账号。';

  @override
  String get deleteDone => '你的账号将在 7 天后清除。想保留请在那之前登录。';

  @override
  String get deleteCancelled => '欢迎回来！你的账号保留了。';

  @override
  String get errorOffline => '好像没有网络。请稍后再试。';

  @override
  String get errorNotSent => '分享失败，什么都没有发送，请重试。';

  @override
  String get errorCode => '验证码错误或已过期。';

  @override
  String get errorTooMany => '尝试太多次了，请等几分钟。';

  @override
  String get errorSlow => '比平时慢一些，请查看你的邮箱';

  @override
  String get errorMail => '邮件发送失败，请稍后再试。';

  @override
  String get errorInviteClosed => '这个码已失效，请要一个新的。';

  @override
  String get errorOwnInvite => '这是你自己的码，请发给另一半。';

  @override
  String get errorAlreadyPaired => '你们中有一位已和别人配对。';

  @override
  String get errorPaused => '分享已暂停，请先在设置中恢复。';

  @override
  String get errorMomentPassed => '那个瞬间已经过去了。';

  @override
  String get errorStatusChanged => '你的瞬间在另一部手机上被更改了。看一看再试。';

  @override
  String get errorOther => '出了点问题，请重试。';

  @override
  String get welcomeTitle => '更近一点，\n即使相隔遥远。';

  @override
  String get welcomeBody => '把一句轻轻的“我想你”，直接送到另一半的主屏幕。';

  @override
  String get welcomeGuest => '先以访客身份看看';

  @override
  String get welcomeStart => '创建账号';

  @override
  String get welcomeHaveAccount => '已有账号？';

  @override
  String get welcomeSignIn => '登录';

  @override
  String get tabHome => '首页';

  @override
  String get tabWidgets => '小组件';

  @override
  String get tabPersonalize => '装扮';

  @override
  String previewPartner(String name) {
    return '$name，预览中的另一半';
  }

  @override
  String previewWith(String name) {
    return '与 $name 的预览';
  }

  @override
  String get previewNote => '不会发送任何内容。';

  @override
  String get previewNext => '换一个';

  @override
  String get previewConnect => '与另一半连接';

  @override
  String get previewOnly => '仅为预览 · 未发送';

  @override
  String get previewReset => '重置预览';

  @override
  String get previewExit => '退出预览';

  @override
  String get previewSettings => '预览';

  @override
  String get previewHelp => '你正在无账号浏览。尝试的内容只留在此手机上。';

  @override
  String get previewContinue => '继续看看';

  @override
  String get needsPartnerBody => '这里需要你们两个。邀请你的那个人，瞬间和抱抱就能传到彼此的手机。';

  @override
  String get needsAccountTitle => '准备好正式开始了吗？';

  @override
  String get needsAccountBody => '创建账号或登录，然后邀请你的那个人。预览中的内容不会发送。';

  @override
  String get explore => '先看看';

  @override
  String get keepLookTitle => '保留预览的样子？';

  @override
  String get keepLookBody => '浏览时你选了颜色和房间。这个账号也用它们吗？';

  @override
  String get keepLookYes => '保留';

  @override
  String get keepLookNo => '重新开始';

  @override
  String get statusInMeeting => '开会中';

  @override
  String get statusStudying => '学习中';

  @override
  String get statusFocusing => '专注中';

  @override
  String get statusOnMyWay => '在路上';

  @override
  String get statusTravelling => '旅行中';

  @override
  String get statusTakingBreak => '休息一下';

  @override
  String get statusNeedHug => '想要抱抱';

  @override
  String get statusThinkingOfYou => '在想你';

  @override
  String get statusLoveYou => '爱你';

  @override
  String get statusEating => '吃饭中';

  @override
  String get statusWorkingOut => '健身中';

  @override
  String get statusWatching => '追剧中';

  @override
  String get statusGaming => '玩游戏中';

  @override
  String get statusUnwell => '不太舒服';

  @override
  String get agoNow => '刚刚';

  @override
  String agoSeconds(int count) {
    return '$count 秒前';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 分钟前');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 小时前');
    return '$_temp0';
  }

  @override
  String get agoYesterday => '昨天';

  @override
  String agoSecondsSpoken(int count) {
    return '$count 秒前';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 分钟前');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 小时前');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return '还剩 $time';
  }

  @override
  String tomorrowAt(String time) {
    return '明天 $time';
  }

  @override
  String get momentsTitle => '瞬间';

  @override
  String get groupTogether => '在一起';

  @override
  String get groupFocus => '专注';

  @override
  String get groupDaily => '每一天';

  @override
  String get yourMoment => '你的瞬间';

  @override
  String get shareMoment => '分享一个瞬间';

  @override
  String get firstMoment => '分享第一个瞬间';

  @override
  String get seeAll => '查看全部';

  @override
  String get shareMissingYou => '想你';

  @override
  String get shareFreeForCall => '通话吗？';

  @override
  String get shareSleeping => '晚安';

  @override
  String get shareWatching => '追剧';

  @override
  String get shareUnwell => '不舒服';

  @override
  String get nothingYet => '还没有瞬间';

  @override
  String minutesShort(int count) {
    return '$count 分';
  }

  @override
  String hoursShort(int count) {
    return '$count 时';
  }

  @override
  String get howLong => '多长时间？';

  @override
  String get untilWhen => '到几点？';

  @override
  String get custom => '自定义';

  @override
  String get customMinutes => '分钟，5 到 1440';

  @override
  String visibleTo(String time, String name) {
    return '到 $time · $name 可见';
  }

  @override
  String get share => '分享';

  @override
  String addMinutes(int count) {
    return '+$count 分钟';
  }

  @override
  String get changeEnd => '更改结束时间';

  @override
  String get endNow => '立即结束';

  @override
  String replaceTitle(String moment) {
    return '替换“$moment”？';
  }

  @override
  String replaceBody(String name, String next) {
    return '一次只能分享一个瞬间。$name 将看到“$next”。';
  }

  @override
  String get replaceYes => '替换';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => '瞬间已结束';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return '现在到 $time';
  }

  @override
  String get widgetsTitle => '小组件';

  @override
  String widgetsBody(String name) {
    return '$name 就在你的主屏幕上。画面会在手机刷新时更新，可能需要一点时间。';
  }

  @override
  String get widgetAdd => '添加小组件';

  @override
  String get widgetCustomize => '装扮小组件';

  @override
  String get widgetLater => '以后再说';

  @override
  String get widgetSmall => '小';

  @override
  String get widgetWide => '宽';

  @override
  String get widgetSize => '大小';

  @override
  String get widgetColor => '颜色';

  @override
  String get widgetSignature => '原色';

  @override
  String get widgetMatchApp => '跟随应用';

  @override
  String get widgetMatchMoment => '跟随瞬间';

  @override
  String get widgetOnHome => '在你的主屏幕上';

  @override
  String get widgetNew => '新的小组件';

  @override
  String get widgetDesign => '设计';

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
  String get widgetApplied => '已保存，小组件正在重绘。';

  @override
  String get widgetAsked => '手机正在询问是否添加。';

  @override
  String get widgetPlaced => '已在你的主屏幕上';

  @override
  String get widgetManual => '1. 按住主屏幕的空白处。\n2. 点按“小组件”，找到 Moly。\n3. 把小组件拖到想要的位置。\n然后在这里选择设计。';

  @override
  String get widgetManualIos => '小组件会使用这里选择的样子。只想改一个时，按住它并点按 Edit Widget。';

  @override
  String get widgetManualTitle => '自己添加';

  @override
  String get widgetName => '显示昵称';

  @override
  String get widgetDays => '显示纪念日';

  @override
  String get widgetDaysBody => '在宽小组件上';

  @override
  String get widgetCalm => '减少装饰';

  @override
  String get widgetHideBody => '所有 Moly 小组件都会显示一颗心，而不是另一半。你的分享照常进行。';

  @override
  String widgetHint(String name) {
    return '不打开 Moly 也能看到 $name。';
  }

  @override
  String get designPinkHeart => '粉色爱心';

  @override
  String get designMoonlight => '月光';

  @override
  String get designBloom => '花开';

  @override
  String get designPostcard => '明信片';

  @override
  String get designSimple => '简约';

  @override
  String get designWindowSeat => '窗边';

  @override
  String get designLoveLetter => '情书';

  @override
  String get designStorybook => '故事书';

  @override
  String get designHeartLocket => '爱心吊坠';

  @override
  String get designNightGarden => '夜色花园';

  @override
  String get personalizeTitle => '装扮成你的样子';

  @override
  String get personalizeBody => '只改变这部手机。另一半的样子不变。';

  @override
  String get personalizeHint => '颜色、房间和明信片，只用于这部手机。';

  @override
  String get personalizeOpen => '装扮';

  @override
  String get previewHome => '首页';

  @override
  String get previewPostcard => '明信片';

  @override
  String get previewWidget => '小组件';

  @override
  String get themes => '主题';

  @override
  String get themeBlush => '绯红';

  @override
  String get themeLavender => '薰衣草';

  @override
  String get themeSage => '鼠尾草';

  @override
  String get themeMidnight => '午夜';

  @override
  String get themePicnic => '蜜桃野餐';

  @override
  String get themeCafe => '雨天咖啡馆';

  @override
  String get themeRose => '玫瑰花园';

  @override
  String get themeStarglow => '星光';

  @override
  String get themeCherry => '樱花';

  @override
  String get themeOcean => '海风';

  @override
  String get themeAutumn => '秋日信笺';

  @override
  String get themeWinter => '冬日微光';

  @override
  String get frames => '明信片';

  @override
  String get framePaper => '纸张';

  @override
  String get frameHeart => '爱心';

  @override
  String get framePearl => '珍珠';

  @override
  String get frameRibbon => '丝带';

  @override
  String get brightness => '浅色与深色';

  @override
  String get brightnessSystem => '跟随手机';

  @override
  String get brightnessLight => '浅色';

  @override
  String get brightnessDark => '深色';

  @override
  String get rooms => '背景';

  @override
  String get roomTheme => '主题房间';

  @override
  String get roomDay => '晚上换成月光房间';

  @override
  String get roomDayBody => '按此手机时间，晚上 7 点到早上 6 点。';

  @override
  String get accent => '自选颜色';

  @override
  String get accentNone => '主题颜色';

  @override
  String get accentUnfit => '这个颜色在这里不易阅读，请试试更深或更浅的。';

  @override
  String get characters => '角色';

  @override
  String get charactersBody => '小小的你，另一半看得到。';

  @override
  String get shortcuts => '快捷方式';

  @override
  String get shortcutsBody => '它们排在首页最前面。拖动排序，向左滑动移除。';

  @override
  String get shortcutAdd => '添加快捷方式';

  @override
  String get shortcutChange => '更改快捷方式';

  @override
  String get shortcutRemove => '移除';

  @override
  String get shortcutPick => '选择你的最爱';

  @override
  String shortcutPickBody(int count, int most) {
    return '首页 $most 个位置中的 $count 个';
  }

  @override
  String get ownTitle => '你的自定义';

  @override
  String get ownNew => '新建';

  @override
  String get ownPage => '你的专属瞬间';

  @override
  String get ownPictures => '图片';

  @override
  String get ownEmoji => '表情';

  @override
  String get ownAnyEmoji => '其他表情';

  @override
  String get ownHint => '做饭中';

  @override
  String get ownMade => '可以固定到首页或调整顺序。';

  @override
  String get ownDeleteBody => '它也会从首页消失。';

  @override
  String get ownEdit => '编辑瞬间';

  @override
  String get usualLength => '常用时长';

  @override
  String get favoriteReply => '最爱的回应';

  @override
  String get favoriteReplyNone => '合适的就好';

  @override
  String get presets => '我的装扮';

  @override
  String presetsBody(int count, int limit) {
    return '已保存 $count/$limit';
  }

  @override
  String get presetSave => '保存这个装扮';

  @override
  String get presetName => '名称';

  @override
  String get presetRename => '重命名';

  @override
  String get presetDelete => '删除';

  @override
  String presetOptions(String name) {
    return '$name 的选项';
  }

  @override
  String presetLimit(int limit) {
    return '你已保存 $limit 个。更高的方案可以保存更多。';
  }

  @override
  String get presetReadOnly => '来自之前的方案，可以使用或删除。';

  @override
  String get presetDeleteBody => '只删除这个已保存的装扮。Moly 保持现在的样子。';

  @override
  String presetDeleteTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get schedule => '时间表';

  @override
  String scheduleBody(int count) {
    return '在一天的某个时间换成已保存的装扮。最多 $count 个。';
  }

  @override
  String get scheduleActive => '现在由时间表决定装扮。在这里应用的内容，会在时间表清空后显示。';

  @override
  String get scheduleAdd => '添加时间';

  @override
  String get scheduleNeedsPreset => '请先保存一个装扮';

  @override
  String get apply => '应用';

  @override
  String get applied => '已保存在此手机';

  @override
  String get reset => '重置';

  @override
  String get resetTitle => '重置 Moly 的样子？';

  @override
  String get resetBody => '颜色、房间、明信片和快捷方式会恢复到最初。已保存的装扮会保留。';

  @override
  String includedIn(String plan) {
    return '包含在 $plan 中';
  }

  @override
  String lockedApply(String plan) {
    return '这个装扮用到了 $plan 的内容。你可以在这里继续欣赏。';
  }

  @override
  String get seePlans => '查看方案';

  @override
  String get plans => '方案';

  @override
  String get plansTitle => '选择适合你们的';

  @override
  String get plansBody => '让你们相连的一切，对双方都免费。方案只是增加更多装扮方式。';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => '无需付费';

  @override
  String get planFreeBody => '所有瞬间、计时、回应、配对和隐私。两种图片小组件。';

  @override
  String get planMonthly => '每月';

  @override
  String get planYearly => '每年';

  @override
  String planInstead(String price, String before) {
    return '$price，十二个单月为 $before';
  }

  @override
  String planSave(int percent) {
    return '省 $percent%';
  }

  @override
  String get planOnce => '一次付费，永久拥有';

  @override
  String planOncePrice(String price) {
    return '一次性 $price';
  }

  @override
  String planPerMonth(String price) {
    return '每月 $price';
  }

  @override
  String planPerYear(String price) {
    return '每年 $price';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets 款小组件设计、$themes 个主题、$rooms 个房间';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits 套相配服装、', zero: '');
    String _temp1 = intl.Intl.pluralLogic(presets, locale: localeName, other: '$presets 个保存的装扮');
    return '$frames 款明信片、$_temp0$_temp1';
  }

  @override
  String get planCustom => '自选颜色和装扮时间表';

  @override
  String get planLifetime => 'Pro 的全部内容，永久拥有';

  @override
  String get planCovers => '你们两个都包含';

  @override
  String planAll(String plan) {
    return '$plan 的全部内容';
  }

  @override
  String planMoreThemes(int count) {
    return '另外 $count 个主题，各有自己的房间';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '另外 $frames 款明信片和 $outfits 套花纹服装';
  }

  @override
  String planMoreWidgets(int count) {
    return '另外 $count 款小组件设计';
  }

  @override
  String planMorePresets(int count) {
    return '最多保存 $count 个装扮';
  }

  @override
  String get planNoSubscription => '一次付费，无需订阅';

  @override
  String get planWidgets => '小组件设计';

  @override
  String get planCompare => '对比';

  @override
  String get planCompareNote => 'Lifetime 包含 Pro 的一切。';

  @override
  String get planRowMonth => '每月价格';

  @override
  String get planRowYear => '每年价格';

  @override
  String get planRowMoments => '瞬间、回应和配对';

  @override
  String get planRowWidgets => '小组件设计';

  @override
  String get planRowThemes => '主题和房间';

  @override
  String get planRowFrames => '明信片';

  @override
  String get planRowPresets => '保存的装扮';

  @override
  String get planHas => '有';

  @override
  String get planHasNot => '无';

  @override
  String get planOffShort => '尚未开售，价格可能变动。';

  @override
  String get planOpenPersonalize => '在“装扮”中试试';

  @override
  String get planCurrent => '你的方案';

  @override
  String get planThroughPartner => '由另一半的方案包含';

  @override
  String get planPending => '购买正在等待商店确认。';

  @override
  String get planGrace => '商店未能续订。重试期间方案仍可使用。';

  @override
  String planCanceled(String date) {
    return '不会续订，可用至 $date。';
  }

  @override
  String planUntil(String date) {
    return '将于 $date 续订。';
  }

  @override
  String get planEnded => '你的方案已结束。你的选择已保留，续订后会恢复。';

  @override
  String planBuy(String plan) {
    return '获取 $plan';
  }

  @override
  String get planKeepFree => '继续使用 Free';

  @override
  String get planOff => '尚未开售。现在就能在“装扮”中试用所有样子。';

  @override
  String get planTest => '测试商店，不是真钱。';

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
  String get planRestore => '恢复购买';

  @override
  String get planRestored => '你的购买已是最新';

  @override
  String get planNothing => '此账号没有购买记录';

  @override
  String get planTerms => '订阅会持续续订，直到你在商店取消，至少要在下次付款前一天。购买归你所有，配对期间另一半也包含在内。';

  @override
  String get planLifetimeNote => '已经订阅了？购买 Lifetime 不会取消订阅，请在商店中结束它。';

  @override
  String get planLifetimeRunning => '你有正在进行的订阅。Lifetime 不会取消它，所以也请在商店中结束。';

  @override
  String get planNeedsAccount => '请先登录，这样方案才属于你';

  @override
  String get planTestTitle => '测试购买';

  @override
  String planTestBody(String plan) {
    return '这是测试服务器。无需付费即可开启 $plan。';
  }

  @override
  String get planPrivacy => '我们只保存购买凭据和到期日，不保存付款信息。';

  @override
  String get settingsAppearance => '外观和小组件';

  @override
  String get settingsAccessibility => '文字大小、对比度和动态效果跟随手机设置。Moly 的颜色在每个主题中都清晰易读。';

  @override
  String get settingsLicences => '许可';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get legalTerms => '使用条款';

  @override
  String get legalPrivacy => '隐私政策';

  @override
  String legalVersion(String date) {
    return '$date 版本';
  }

  @override
  String get legalKeep => '保存或分享副本';

  @override
  String get legalDraft => '这是草稿，双括号中的内容尚未补全。';

  @override
  String agreeTerms(int age, String terms) {
    return '我已年满 $age 岁，并同意$terms。';
  }

  @override
  String get agreeMissing => '请勾选方框以继续';

  @override
  String get settingsAbout => '关于';

  @override
  String get language => '语言';

  @override
  String get legalEnglish => '此文本只有英文版。';

  @override
  String get guide => 'Moly 怎么用';

  @override
  String get guideSkip => '跳过';

  @override
  String get guideNext => '下一步';

  @override
  String get guideHow => '教我怎么做';

  @override
  String get guideOpen => '打开小组件';

  @override
  String get guideShareBody => '轻点一下，另一半就知道你怎么样。';

  @override
  String get guideLove => '送出一点爱';

  @override
  String get guideLoveBody => '抱抱、亲亲，或只是一声嗨。';

  @override
  String get guideHold => '按住不放';

  @override
  String get guideHoldBody => '主屏幕上的空白处。';

  @override
  String get guideEdit => '点按画笔';

  @override
  String get guideEditBody => '有些 iPhone 上显示为 Edit。';

  @override
  String get guideMenu => '点按 Add Widget';

  @override
  String get guideMenuBody => '就是第一个选项。';

  @override
  String get guideFind => '找到 Moly';

  @override
  String get guideFindBody => '输入名称，然后点按它。';

  @override
  String get guideSize => '选择大小';

  @override
  String get guideSizeBody => '滑动，然后点按 Add Widget。';

  @override
  String get guideAdd => '点按“添加小组件”';

  @override
  String get guideAddBody => '在 Moly 的小组件页面。';

  @override
  String get guideAsk => '添加到主屏幕';

  @override
  String get guideAskBody => '手机只会问一次，就这么简单。';

  @override
  String get errorPlan => '这不在你的方案中。';

  @override
  String get togetherFor => '在一起';

  @override
  String get togetherSinceToday => '从今天起在一起';

  @override
  String get today => '今天';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 天');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 年');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days 天';
  }

  @override
  String yearsShort(int years) {
    return '$years 年';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years 年 $days 天';
  }

  @override
  String get anniversaryAdd => '添加纪念日';

  @override
  String get anniversaryChange => '更改日期';

  @override
  String get anniversaryToday => '纪念日快乐';

  @override
  String get anniversaryTitle => '你们是什么时候相遇的？';

  @override
  String anniversarySaved(String name) {
    return '已为你和 $name 保存';
  }

  @override
  String get anniversaryRemoved => '纪念日已移除';

  @override
  String get remove => '移除';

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
  String get errorLimit => '一个瞬间最长 24 小时。';

  @override
  String get errorEnd => '那个时间已经过去了。';

  @override
  String get errorBillingOff => '购买功能尚未开启。';

  @override
  String get errorPurchase => '无法确认这笔购买，没有任何更改。';

  @override
  String get widgetDescription => '另一半的角色和分享的瞬间，会在手机刷新时更新。';

  @override
  String get widgetOpen => '打开 Moly';

  @override
  String get hugSent => '抱抱已送出';

  @override
  String get hiSent => '招呼已送出';

  @override
  String sharedAt(String time) {
    return '$time 分享';
  }

  @override
  String togetherDays(int days) {
    return '在一起 $days 天';
  }

  @override
  String togetherYears(int years) {
    return '在一起 $years 年';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '在一起 $years 年 $days 天';
  }

  @override
  String get agoAfter => ' 前';

  @override
  String get widgetAsChosen => '按 Moly 中的选择';

  @override
  String get widgetLook => '外观';

  @override
  String get widgetLookBody => '为这个小组件选择设计和颜色。';
}
