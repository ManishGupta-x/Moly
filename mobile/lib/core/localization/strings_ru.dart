// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class StringsRu extends Strings {
  StringsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Маленькие моменты любви.';

  @override
  String get retry => 'Ещё раз';

  @override
  String get cancel => 'Отмена';

  @override
  String get back => 'Назад';

  @override
  String get done => 'Готово';

  @override
  String get settings => 'Настройки';

  @override
  String get signUpTitle => 'Присоединяйся к Moly';

  @override
  String get signInTitle => 'С возвращением';

  @override
  String get emailLabel => 'Адрес почты';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Мы пришлём код из 6 цифр.';

  @override
  String get emailHelpMore => 'Пароль не нужен.';

  @override
  String get clear => 'Очистить';

  @override
  String get emailInvalid => 'Это не похоже на адрес почты.';

  @override
  String get sendCode => 'Отправить код';

  @override
  String get codeTitle => 'Проверь почту';

  @override
  String get codeHelp => 'Введи код из 6 цифр, отправленный на';

  @override
  String get codeMissing => 'Код не пришёл?';

  @override
  String get codeResend => 'Отправить ещё раз';

  @override
  String get codeChangeEmail => 'Изменить адрес';

  @override
  String get nameTitle => 'Как тебя зовут?';

  @override
  String get nameHelp => 'Выбери имя, которое твоя половинка\nувидит в Moly.';

  @override
  String get nameLabel => 'Имя или прозвище';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Его можно изменить позже.';

  @override
  String get nameSubmit => 'Создать аккаунт';

  @override
  String stepOf(int step, int count) {
    return '$step из $count';
  }

  @override
  String get codeLabel => 'Код подтверждения';

  @override
  String get codeSubmit => 'Подтвердить почту';

  @override
  String get codeAgain => 'Отправить новый код';

  @override
  String get codeResent => 'Новый код уже в пути';

  @override
  String get characterTitle => 'Твой мини-портрет';

  @override
  String get characterHint => 'Так тебя увидит твоя половинка.';

  @override
  String get nicknameLabel => 'Прозвище';

  @override
  String get nicknameMissing => 'Как тебя зовёт твоя половинка?';

  @override
  String get optionBase => 'Персонаж';

  @override
  String get optionSkin => 'Кожа';

  @override
  String get optionHairColor => 'Волосы';

  @override
  String get optionOutfitColor => 'Одежда';

  @override
  String get outfitSets => 'Одежда с узором';

  @override
  String get outfitSetsBody => 'Подходит к темам. Твоя половинка видит, что на тебе.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number из $count';
  }

  @override
  String get characterSave => 'Это я';

  @override
  String get pairTitle => 'Найдите друг друга';

  @override
  String get pairBody => 'Moly только для вас двоих. Чтобы соединиться, нужно «да» с обеих сторон.';

  @override
  String get pairCreate => 'Создать приглашение';

  @override
  String get pairHaveCode => 'У меня есть код';

  @override
  String get pairCodeLabel => 'Код приглашения';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Войти';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'Последняя связь завершена на этом телефоне. Не закрывай Moly, пока нет сети, чтобы она завершилась у обоих.';

  @override
  String get needsPartnerTitle => 'Сначала нужна половинка';

  @override
  String get inviteTitle => 'Пригласи свою половинку';

  @override
  String get inviteBody => 'Отправь этот код. Он работает один раз, 15 минут.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Код приглашения $code';
  }

  @override
  String get inviteShare => 'Отправить код';

  @override
  String inviteShareText(String code) {
    return 'Мой маленький портрет ждёт на твоём экране. Соединимся в Moly? Мой код: $code';
  }

  @override
  String get inviteWaiting => 'Ждём, пока код введут…';

  @override
  String get inviteCancel => 'Отменить приглашение';

  @override
  String get inviteClosedTitle => 'Приглашение закрыто';

  @override
  String get inviteClosedBody => 'Оно использовано, отменено или истекло. Ничего не отправлено.';

  @override
  String get inviteFresh => 'Начать заново';

  @override
  String confirmTitle(String name) {
    return 'Соединиться с $name?';
  }

  @override
  String get confirmBody =>
      'Вы будете видеть персонажей, моменты и ответы друг друга, и когда они отправлены. Виджет увидит любой, кто посмотрит на телефон.';

  @override
  String get confirmNoLocation => 'Без геолокации и статуса «в сети»';

  @override
  String get confirmAnytime => 'Отключиться можно всегда';

  @override
  String get confirmYes => 'Подтвердить';

  @override
  String get confirmNo => 'Отклонить';

  @override
  String confirmWaiting(String name) {
    return 'Твоё «да» принято. Ждём $name…';
  }

  @override
  String get you => 'Ты';

  @override
  String get togetherTitle => 'Теперь вы вместе!';

  @override
  String get togetherBody => 'Это место у окна теперь ваше.';

  @override
  String get togetherHello => 'Отправить первый привет';

  @override
  String get statusAwake => 'Не сплю';

  @override
  String get statusSleeping => 'Пора спать';

  @override
  String get statusBusy => 'Сейчас не могу';

  @override
  String get statusMissingYou => 'Скучаю';

  @override
  String get statusFreeForCall => 'Можно позвонить';

  @override
  String get statusUnknown => 'Делится моментом';

  @override
  String get statusNone => 'Нет момента';

  @override
  String get sayAwake => 'Уже не сплю!';

  @override
  String get saySleeping => 'Спокойной ночи';

  @override
  String get sayBusy => 'Сейчас не могу';

  @override
  String get sayMissingYou => 'Скучаю по тебе';

  @override
  String get sayFreeForCall => 'Созвонимся?';

  @override
  String get sayOnMyWay => 'Уже в пути!';

  @override
  String get sayTravelling => 'Путешествую';

  @override
  String get sayNeedHug => 'Хочу обнимашек';

  @override
  String get sayLoveYou => 'Люблю тебя';

  @override
  String get sayEating => 'Кушаю';

  @override
  String get sayNone => 'Моментов пока нет';

  @override
  String get sayHug => 'Обнимаю тебя!';

  @override
  String get sayHi => 'Привет!';

  @override
  String get sayKiss => 'Целую тебя!';

  @override
  String get sayMissYouToo => 'Тоже скучаю!';

  @override
  String get sayFreeNow => 'Уже могу говорить!';

  @override
  String get gestureMissYouToo => 'Тоже скучаю';

  @override
  String get gestureHug => 'Обнять';

  @override
  String get gestureHi => 'Привет';

  @override
  String get gestureKiss => 'Поцелуй';

  @override
  String get gestureFreeNow => 'Уже могу';

  @override
  String get gestureBusyNow => 'Не могу';

  @override
  String get sendMissYouToo => 'Тоже скучаю';

  @override
  String get sendHug => 'Обнять';

  @override
  String get sendHi => 'Сказать «привет»';

  @override
  String get sendKiss => 'Поцеловать';

  @override
  String get sendFreeNow => 'Теперь могу говорить';

  @override
  String get sendBusyNow => 'Сейчас не могу';

  @override
  String receivedMissYouToo(String name) {
    return '$name тоже скучает';
  }

  @override
  String receivedHi(String name) {
    return 'Привет от $name';
  }

  @override
  String receivedHug(String name) {
    return '$name тебя обнимает';
  }

  @override
  String receivedKiss(String name) {
    return '$name тебя целует';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name уже может говорить';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name сейчас не может';
  }

  @override
  String receivedUnknown(String name) {
    return '$name думает о тебе';
  }

  @override
  String until(String time) {
    return 'До $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Нет сети · обновлено $time';
  }

  @override
  String sendLove(String name) {
    return 'Немного любви для $name';
  }

  @override
  String fromPartner(String name) {
    return 'От $name';
  }

  @override
  String sentTo(String name) {
    return 'Отправлено: $name';
  }

  @override
  String get editCharacter => 'Изменить персонажа';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count мин';
  }

  @override
  String get pausedBanner => 'Показ на паузе. Включи его в настройках.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Скрыть на этом телефоне';

  @override
  String get settingsPrivacy => 'Показ';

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
  String get settingsPause => 'Поставить на паузу';

  @override
  String get settingsPauseBody =>
      'Убирает текущий момент и останавливает новые. Твоя половинка видит только персонажа.';

  @override
  String get settingsAccount => 'Аккаунт';

  @override
  String disconnect(String name) {
    return 'Отключиться от $name';
  }

  @override
  String disconnectTitle(String name) {
    return 'Отключиться от $name?';
  }

  @override
  String get disconnectBody =>
      'Показ прекратится у обоих, а моменты удалятся. На другом телефоне может остаться последняя картинка, пока он не обновится. Чтобы соединиться снова, опять нужно «да» с обеих сторон.';

  @override
  String get disconnectYes => 'Отключиться';

  @override
  String get logOut => 'Выйти';

  @override
  String get deleteAccount => 'Удалить мой аккаунт';

  @override
  String get deleteTitle => 'Удалить аккаунт?';

  @override
  String get deleteBody =>
      'Связь сразу прервётся у обоих, и ты выйдешь на всех устройствах. Через 7 дней адрес почты, персонаж и всё остальное будут стёрты.\n\nПередумаешь? Войди раньше, и аккаунт останется. Соединиться придётся заново.';

  @override
  String get deleteSendCode => 'Прислать код';

  @override
  String get deleteCodeSent => 'Мы отправили код на твою почту. Введи его, чтобы удалить аккаунт.';

  @override
  String get deleteDone => 'Аккаунт будет стёрт через 7 дней. Войди раньше, чтобы его сохранить.';

  @override
  String get deleteCancelled => 'С возвращением! Аккаунт остаётся.';

  @override
  String get errorOffline => 'Похоже, нет сети. Попробуй через минуту.';

  @override
  String get errorNotSent => 'Не получилось. Ничего не отправлено, попробуй ещё раз.';

  @override
  String get errorCode => 'Код неверный или истёк.';

  @override
  String get errorTooMany => 'Слишком много попыток. Подожди пару минут.';

  @override
  String get errorSlow => 'Это дольше обычного, проверь почту';

  @override
  String get errorMail => 'Не удалось отправить письмо. Попробуй чуть позже.';

  @override
  String get errorInviteClosed => 'Этот код больше не работает. Попроси новый.';

  @override
  String get errorOwnInvite => 'Это твой собственный код. Отправь его своей половинке.';

  @override
  String get errorAlreadyPaired => 'Кто-то из вас уже соединён с другим человеком.';

  @override
  String get errorPaused => 'Показ на паузе. Сначала включи его в настройках.';

  @override
  String get errorMomentPassed => 'Этот момент уже прошёл.';

  @override
  String get errorStatusChanged => 'Момент изменился на другом телефоне. Посмотри и попробуй снова.';

  @override
  String get errorOther => 'Что-то пошло не так. Попробуй ещё раз.';

  @override
  String get welcomeTitle => 'Чуть ближе,\nдаже вдали.';

  @override
  String get welcomeBody => 'Отправь тихое «скучаю по тебе» прямо на экран своей половинки.';

  @override
  String get welcomeGuest => 'Посмотреть без аккаунта';

  @override
  String get welcomeStart => 'Создать аккаунт';

  @override
  String get welcomeHaveAccount => 'Уже есть аккаунт?';

  @override
  String get welcomeSignIn => 'Войти';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabWidgets => 'Виджеты';

  @override
  String get tabPersonalize => 'Оформление';

  @override
  String previewPartner(String name) {
    return '$name, твоя половинка в этом примере';
  }

  @override
  String previewWith(String name) {
    return 'Пример с $name';
  }

  @override
  String get previewNote => 'Ничего не отправляется.';

  @override
  String get previewNext => 'Показать другое';

  @override
  String get previewConnect => 'Соединиться с половинкой';

  @override
  String get previewOnly => 'Только пример · Ничего не отправлено';

  @override
  String get previewReset => 'Сбросить пример';

  @override
  String get previewExit => 'Выйти из примера';

  @override
  String get previewSettings => 'Пример';

  @override
  String get previewHelp => 'Ты смотришь без аккаунта. Всё, что пробуешь, остаётся на этом телефоне.';

  @override
  String get previewContinue => 'Смотреть дальше';

  @override
  String get needsPartnerBody =>
      'Здесь нужны вы оба. Пригласи свою половинку, и моменты с обнимашками дойдут с телефона на телефон.';

  @override
  String get needsAccountTitle => 'Готовы по-настоящему?';

  @override
  String get needsAccountBody =>
      'Создай аккаунт или войди, потом пригласи половинку. Из примера ничего не отправляется.';

  @override
  String get explore => 'Сначала посмотреть';

  @override
  String get keepLookTitle => 'Оставить вид из примера?';

  @override
  String get keepLookBody => 'В примере выбраны цвета и комната. Взять их и для этого аккаунта?';

  @override
  String get keepLookYes => 'Оставить';

  @override
  String get keepLookNo => 'Начать с нуля';

  @override
  String get statusInMeeting => 'На встрече';

  @override
  String get statusStudying => 'Учусь';

  @override
  String get statusFocusing => 'Полная концентрация';

  @override
  String get statusOnMyWay => 'В пути';

  @override
  String get statusTravelling => 'Путешествую';

  @override
  String get statusTakingBreak => 'Перерыв';

  @override
  String get statusNeedHug => 'Хочу обнимашек';

  @override
  String get statusThinkingOfYou => 'Думаю о тебе';

  @override
  String get statusLoveYou => 'Люблю тебя';

  @override
  String get statusEating => 'Кушаю';

  @override
  String get statusWorkingOut => 'Тренируюсь';

  @override
  String get statusWatching => 'Смотрю сериал';

  @override
  String get statusGaming => 'Играю';

  @override
  String get statusUnwell => 'Мне нездоровится';

  @override
  String get agoNow => 'Только что';

  @override
  String agoSeconds(int count) {
    return '$count с назад';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мин назад',
      many: '$count мин назад',
      few: '$count мин назад',
      one: '$count мин назад',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ч назад',
      many: '$count ч назад',
      few: '$count ч назад',
      one: '$count ч назад',
    );
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Вчера';

  @override
  String agoSecondsSpoken(int count) {
    return '$count секунд назад';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'Ещё $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'завтра $time';
  }

  @override
  String get momentsTitle => 'Моменты';

  @override
  String get groupTogether => 'Вместе';

  @override
  String get groupFocus => 'Дела';

  @override
  String get groupDaily => 'Каждый день';

  @override
  String get yourMoment => 'Твой момент';

  @override
  String get shareMoment => 'Поделись моментом';

  @override
  String get firstMoment => 'Поделись первым моментом';

  @override
  String get seeAll => 'Показать все';

  @override
  String get shareMissingYou => 'Скучаю';

  @override
  String get shareFreeForCall => 'Созвонимся?';

  @override
  String get shareSleeping => 'Спокойной ночи';

  @override
  String get shareWatching => 'Сериал';

  @override
  String get shareUnwell => 'Болею';

  @override
  String get nothingYet => 'Моментов пока нет';

  @override
  String minutesShort(int count) {
    return '$count мин';
  }

  @override
  String hoursShort(int count) {
    return '$count ч';
  }

  @override
  String get howLong => 'Надолго?';

  @override
  String get untilWhen => 'До какого времени?';

  @override
  String get custom => 'Своё';

  @override
  String get customMinutes => 'Минуты, от 5 до 1440';

  @override
  String visibleTo(String time, String name) {
    return 'До $time · видно: $name';
  }

  @override
  String get share => 'Поделиться';

  @override
  String addMinutes(int count) {
    return '+$count мин';
  }

  @override
  String get changeEnd => 'Изменить время';

  @override
  String get endNow => 'Завершить сейчас';

  @override
  String replaceTitle(String moment) {
    return 'Заменить «$moment»?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Можно делиться одним моментом. $name увидит «$next».';
  }

  @override
  String get replaceYes => 'Заменить';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Момент завершён';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Теперь до $time';
  }

  @override
  String get widgetsTitle => 'Виджеты';

  @override
  String widgetsBody(String name) {
    return '$name на твоём экране. Картинка меняется, когда телефон обновляется. Это может занять время.';
  }

  @override
  String get widgetAdd => 'Добавить виджет';

  @override
  String get widgetCustomize => 'Настроить виджет';

  @override
  String get widgetLater => 'Может, позже';

  @override
  String get widgetSmall => 'Маленький';

  @override
  String get widgetWide => 'Широкий';

  @override
  String get widgetSize => 'Размер';

  @override
  String get widgetColor => 'Цвет';

  @override
  String get widgetSignature => 'Исходный';

  @override
  String get widgetMatchApp => 'Как в приложении';

  @override
  String get widgetMatchMoment => 'Как момент';

  @override
  String get widgetOnHome => 'На твоём экране';

  @override
  String get widgetNew => 'Новый виджет';

  @override
  String get widgetDesign => 'Дизайн';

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
  String get widgetApplied => 'Сохранено. Виджет перерисовывается.';

  @override
  String get widgetAsked => 'Телефон спрашивает, добавить ли его.';

  @override
  String get widgetPlaced => 'Он уже на твоём экране';

  @override
  String get widgetManual =>
      '1. Нажми и удерживай пустое место на экране.\n2. Нажми «Виджеты» и найди Moly.\n3. Перетащи виджет куда хочешь.\nПотом выбери здесь его дизайн.';

  @override
  String get widgetManualIos =>
      'Виджеты выглядят так, как выбрано здесь. Чтобы изменить один, удерживай его и нажми Edit Widget.';

  @override
  String get widgetManualTitle => 'Добавить вручную';

  @override
  String get widgetName => 'Показывать прозвище';

  @override
  String get widgetDays => 'Показывать годовщину';

  @override
  String get widgetDaysBody => 'На широком виджете';

  @override
  String get widgetCalm => 'Меньше украшений';

  @override
  String get widgetHideBody => 'Каждый виджет Moly показывает сердце вместо половинки. Ты делишься как обычно.';

  @override
  String widgetHint(String name) {
    return '$name без открытия Moly.';
  }

  @override
  String get designPinkHeart => 'Розовое сердце';

  @override
  String get designMoonlight => 'Лунный свет';

  @override
  String get designBloom => 'Цветение';

  @override
  String get designPostcard => 'Открытка';

  @override
  String get designSimple => 'Простой';

  @override
  String get designWindowSeat => 'У окна';

  @override
  String get designLoveLetter => 'Любовное письмо';

  @override
  String get designStorybook => 'Книга сказок';

  @override
  String get designHeartLocket => 'Медальон';

  @override
  String get designNightGarden => 'Ночной сад';

  @override
  String get personalizeTitle => 'Сделай своим';

  @override
  String get personalizeBody => 'Меняется только этот телефон. У половинки всё остаётся как было.';

  @override
  String get personalizeHint => 'Цвета, комнаты и открытки только для этого телефона.';

  @override
  String get personalizeOpen => 'Оформление';

  @override
  String get previewHome => 'Главная';

  @override
  String get previewPostcard => 'Открытка';

  @override
  String get previewWidget => 'Виджет';

  @override
  String get themes => 'Темы';

  @override
  String get themeBlush => 'Румянец';

  @override
  String get themeLavender => 'Лаванда';

  @override
  String get themeSage => 'Шалфей';

  @override
  String get themeMidnight => 'Полночь';

  @override
  String get themePicnic => 'Персиковый пикник';

  @override
  String get themeCafe => 'Дождь и кафе';

  @override
  String get themeRose => 'Розовый сад';

  @override
  String get themeStarglow => 'Сияние звёзд';

  @override
  String get themeCherry => 'Цвет вишни';

  @override
  String get themeOcean => 'Морской бриз';

  @override
  String get themeAutumn => 'Письма осени';

  @override
  String get themeWinter => 'Зимнее сияние';

  @override
  String get frames => 'Открытки';

  @override
  String get framePaper => 'Бумага';

  @override
  String get frameHeart => 'Сердечки';

  @override
  String get framePearl => 'Жемчуг';

  @override
  String get frameRibbon => 'Лента';

  @override
  String get brightness => 'Светлая и тёмная';

  @override
  String get brightnessSystem => 'Как на телефоне';

  @override
  String get brightnessLight => 'Светлая';

  @override
  String get brightnessDark => 'Тёмная';

  @override
  String get rooms => 'Фоны';

  @override
  String get roomTheme => 'Комната темы';

  @override
  String get roomDay => 'Вечером комната при луне';

  @override
  String get roomDayBody => 'С 19:00 до 6:00 по часам этого телефона.';

  @override
  String get accent => 'Свой цвет';

  @override
  String get accentNone => 'Цвет темы';

  @override
  String get accentUnfit => 'Этот цвет здесь плохо читается. Попробуй темнее или светлее.';

  @override
  String get characters => 'Персонажи';

  @override
  String get charactersBody => 'Твой маленький портрет. Его видит твоя половинка.';

  @override
  String get shortcuts => 'Избранное';

  @override
  String get shortcutsBody => 'Стоит первым на главной. Перетащи, чтобы упорядочить, смахни влево, чтобы убрать.';

  @override
  String get shortcutAdd => 'Добавить момент';

  @override
  String get shortcutChange => 'Изменить избранное';

  @override
  String get shortcutRemove => 'Убрать';

  @override
  String get shortcutPick => 'Выбери любимые';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count из $most мест на главной';
  }

  @override
  String get ownTitle => 'Твои моменты';

  @override
  String get ownNew => 'Новый';

  @override
  String get ownPage => 'Свой момент';

  @override
  String get ownPictures => 'Рисунки';

  @override
  String get ownEmoji => 'Эмодзи';

  @override
  String get ownAnyEmoji => 'Другой эмодзи';

  @override
  String get ownHint => 'Готовлю ужин';

  @override
  String get ownMade => 'Закрепи на главной или поменяй порядок.';

  @override
  String get ownDeleteBody => 'С главной он тоже исчезнет.';

  @override
  String get ownEdit => 'Изменить момент';

  @override
  String get usualLength => 'Обычная длительность';

  @override
  String get favoriteReply => 'Любимый ответ';

  @override
  String get favoriteReplyNone => 'Что подойдёт';

  @override
  String get presets => 'Мои стили';

  @override
  String presetsBody(int count, int limit) {
    return 'Сохранено: $count из $limit';
  }

  @override
  String get presetSave => 'Сохранить этот стиль';

  @override
  String get presetName => 'Название';

  @override
  String get presetRename => 'Переименовать';

  @override
  String get presetDelete => 'Удалить';

  @override
  String presetOptions(String name) {
    return 'Действия: $name';
  }

  @override
  String presetLimit(int limit) {
    return 'Сохранено $limit. В большем тарифе места больше.';
  }

  @override
  String get presetReadOnly => 'Из прежнего тарифа. Можно использовать или удалить.';

  @override
  String get presetDeleteBody => 'Удалится только этот стиль. Moly останется как есть.';

  @override
  String presetDeleteTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get schedule => 'Расписание';

  @override
  String scheduleBody(int count) {
    return 'В нужное время включает сохранённый стиль. До $count.';
  }

  @override
  String get scheduleActive =>
      'Сейчас стиль выбирает расписание. То, что применишь здесь, появится, когда расписание опустеет.';

  @override
  String get scheduleAdd => 'Добавить время';

  @override
  String get scheduleNeedsPreset => 'Сначала сохрани стиль';

  @override
  String get apply => 'Применить';

  @override
  String get applied => 'Сохранено на этом телефоне';

  @override
  String get reset => 'Сбросить';

  @override
  String get resetTitle => 'Сбросить вид Moly?';

  @override
  String get resetBody => 'Цвета, комната, открытка и избранное вернутся к началу. Сохранённые стили останутся.';

  @override
  String includedIn(String plan) {
    return 'Входит в $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'В этом стиле есть что-то из $plan. Здесь его можно смотреть и дальше.';
  }

  @override
  String get seePlans => 'Смотреть тарифы';

  @override
  String get plans => 'Тарифы';

  @override
  String get plansTitle => 'Выберите то, что вам подходит';

  @override
  String get plansBody => 'Всё, что вас связывает, бесплатно для обоих. Тарифы лишь добавляют украшений.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Платить не нужно';

  @override
  String get planFreeBody => 'Все моменты, таймеры, ответы, связь и приватность. Оба виджета с картинкой.';

  @override
  String get planMonthly => 'За месяц';

  @override
  String get planYearly => 'За год';

  @override
  String planInstead(String price, String before) {
    return '$price вместо $before за двенадцать месяцев по одному';
  }

  @override
  String planSave(int percent) {
    return 'Выгода $percent %';
  }

  @override
  String get planOnce => 'Один платёж навсегда';

  @override
  String planOncePrice(String price) {
    return '$price один раз';
  }

  @override
  String planPerMonth(String price) {
    return '$price в месяц';
  }

  @override
  String planPerYear(String price) {
    return '$price в год';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return 'Дизайны виджетов: $widgets, темы: $themes, комнаты: $rooms';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: 'наряды: $outfits, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(presets, locale: localeName, other: 'стили: $presets');
    return 'Открытки: $frames, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Свой цвет и расписание для стилей';

  @override
  String get planLifetime => 'Всё из Pro навсегда';

  @override
  String get planCovers => 'Для вас обоих';

  @override
  String planAll(String plan) {
    return 'Всё из $plan';
  }

  @override
  String planMoreThemes(int count) {
    return 'Ещё темы: $count, у каждой своя комната';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return 'Ещё открытки: $frames, наряды с узором: $outfits';
  }

  @override
  String planMoreWidgets(int count) {
    return 'Ещё дизайны виджетов: $count';
  }

  @override
  String planMorePresets(int count) {
    return 'Сохранённые стили: до $count';
  }

  @override
  String get planNoSubscription => 'Один платёж, без подписки';

  @override
  String get planWidgets => 'Дизайны виджетов';

  @override
  String get planCompare => 'Сравнение';

  @override
  String get planCompareNote => 'В Lifetime есть всё, что есть в Pro.';

  @override
  String get planRowMonth => 'Цена в месяц';

  @override
  String get planRowYear => 'Цена в год';

  @override
  String get planRowMoments => 'Моменты, ответы и связь';

  @override
  String get planRowWidgets => 'Дизайны виджетов';

  @override
  String get planRowThemes => 'Темы и комнаты';

  @override
  String get planRowFrames => 'Открытки';

  @override
  String get planRowPresets => 'Сохранённые стили';

  @override
  String get planHas => 'да';

  @override
  String get planHasNot => 'нет';

  @override
  String get planOffShort => 'Пока не продаётся. Цены могут измениться.';

  @override
  String get planOpenPersonalize => 'Попробовать в «Оформлении»';

  @override
  String get planCurrent => 'Твой тариф';

  @override
  String get planThroughPartner => 'Включён через половинку';

  @override
  String get planPending => 'Покупка ждёт ответа магазина.';

  @override
  String get planGrace => 'Магазин не смог продлить. Тариф работает, пока он пробует снова.';

  @override
  String planCanceled(String date) {
    return 'Не продлится. Твой до $date.';
  }

  @override
  String planUntil(String date) {
    return 'Продлится $date.';
  }

  @override
  String get planEnded => 'Тариф закончился. Твой выбор сохранён и вернётся после продления.';

  @override
  String planBuy(String plan) {
    return 'Взять $plan';
  }

  @override
  String get planKeepFree => 'Остаться на Free';

  @override
  String get planOff => 'Пока не продаётся. Любой стиль уже можно попробовать в «Оформлении».';

  @override
  String get planTest => 'Тестовый магазин. Без настоящих денег.';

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
  String get planRestore => 'Восстановить покупки';

  @override
  String get planRestored => 'Покупки актуальны';

  @override
  String get planNothing => 'Для этого аккаунта покупок нет';

  @override
  String get planTerms =>
      'Подписка продлевается, пока ты не отменишь её в магазине, минимум за день до следующего платежа. Покупка твоя. Половинка включена, пока вы соединены.';

  @override
  String get planLifetimeNote => 'Уже есть подписка? Lifetime её не отменяет. Заверши её в магазине.';

  @override
  String get planLifetimeRunning =>
      'У тебя активная подписка. Lifetime её не отменяет, поэтому заверши её и в магазине.';

  @override
  String get planNeedsAccount => 'Сначала войди, чтобы тариф был твоим';

  @override
  String get planTestTitle => 'Тестовая покупка';

  @override
  String planTestBody(String plan) {
    return 'Это тестовый сервер. $plan включается без оплаты.';
  }

  @override
  String get planPrivacy => 'Мы храним ссылку на покупку и дату её окончания, но не платёжные данные.';

  @override
  String get settingsAppearance => 'Вид и виджеты';

  @override
  String get settingsAccessibility =>
      'Размер текста, контраст и движение берутся из настроек телефона. Цвета Moly хорошо читаются в любой теме.';

  @override
  String get settingsLicences => 'Лицензии';

  @override
  String settingsVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get legalTerms => 'Условия использования';

  @override
  String get legalPrivacy => 'Политика конфиденциальности';

  @override
  String legalVersion(String date) {
    return 'Версия от $date';
  }

  @override
  String get legalKeep => 'Сохранить или отправить копию';

  @override
  String get legalDraft => 'Это черновик. Данные в двойных скобках ещё не вписаны.';

  @override
  String agreeTerms(int age, String terms) {
    return 'Мне есть $age лет, и я принимаю документ «$terms».';
  }

  @override
  String get agreeMissing => 'Поставь галочку, чтобы продолжить';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get language => 'Язык';

  @override
  String get legalEnglish => 'Этот текст есть только на английском.';

  @override
  String get guide => 'Как работает Moly';

  @override
  String get guideSkip => 'Пропустить';

  @override
  String get guideNext => 'Дальше';

  @override
  String get guideHow => 'Покажи как';

  @override
  String get guideOpen => 'Открыть виджеты';

  @override
  String get guideShareBody => 'Одно касание покажет половинке, как ты.';

  @override
  String get guideLove => 'Отправь немного любви';

  @override
  String get guideLoveBody => 'Обнять, поцеловать или просто сказать «привет».';

  @override
  String get guideHold => 'Нажми и держи';

  @override
  String get guideHoldBody => 'Пустое место на экране.';

  @override
  String get guideEdit => 'Нажми на кисточку';

  @override
  String get guideEditBody => 'На некоторых iPhone там написано Edit.';

  @override
  String get guideMenu => 'Нажми Add Widget';

  @override
  String get guideMenuBody => 'Это первый пункт.';

  @override
  String get guideFind => 'Найди Moly';

  @override
  String get guideFindBody => 'Введи название и нажми на него.';

  @override
  String get guideSize => 'Выбери размер';

  @override
  String get guideSizeBody => 'Смахни, потом нажми Add Widget.';

  @override
  String get guideAdd => '«Добавить виджет»';

  @override
  String get guideAddBody => 'В Moly, на странице «Виджеты».';

  @override
  String get guideAsk => 'Добавь на экран';

  @override
  String get guideAskBody => 'Телефон спросит один раз. Вот и всё.';

  @override
  String get errorPlan => 'Этого нет в твоём тарифе.';

  @override
  String get togetherFor => 'Вместе уже';

  @override
  String get togetherSinceToday => 'Вместе с сегодняшнего дня';

  @override
  String get today => 'сегодня';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: '$count год',
    );
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days дн';
  }

  @override
  String yearsShort(int years) {
    return '$years г';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years г $days дн';
  }

  @override
  String get anniversaryAdd => 'Добавить годовщину';

  @override
  String get anniversaryChange => 'Изменить дату';

  @override
  String get anniversaryToday => 'С годовщиной';

  @override
  String get anniversaryTitle => 'Когда вы познакомились?';

  @override
  String anniversarySaved(String name) {
    return 'Сохранено для тебя и $name';
  }

  @override
  String get anniversaryRemoved => 'Годовщина убрана';

  @override
  String get remove => 'Убрать';

  @override
  String get save => 'Сохранить';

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
  String get errorLimit => 'Момент длится не больше 24 часов.';

  @override
  String get errorEnd => 'Это время уже прошло.';

  @override
  String get errorBillingOff => 'Покупки пока не включены.';

  @override
  String get errorPurchase => 'Не удалось подтвердить покупку. Ничего не изменилось.';

  @override
  String get widgetDescription => 'Персонаж твоей половинки и её момент. Меняется, когда телефон обновляется.';

  @override
  String get widgetOpen => 'Открыть Moly';

  @override
  String get hugSent => 'Отправлено';

  @override
  String get hiSent => 'Привет отправлен';

  @override
  String sharedAt(String time) {
    return 'Отправлено в $time';
  }

  @override
  String togetherDays(int days) {
    return 'Вместе $days дн';
  }

  @override
  String togetherYears(int years) {
    return 'Вместе $years г';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return 'Вместе $years г $days дн';
  }

  @override
  String get agoAfter => ' назад';

  @override
  String get widgetAsChosen => 'Как в Moly';

  @override
  String get widgetLook => 'Вид';

  @override
  String get widgetLookBody => 'Выбери дизайн и цвета для этого виджета.';
}
