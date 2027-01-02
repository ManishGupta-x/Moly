// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class StringsDe extends Strings {
  StringsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Kleine Momente voller Liebe.';

  @override
  String get retry => 'Nochmal versuchen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get back => 'Zurück';

  @override
  String get done => 'Fertig';

  @override
  String get settings => 'Einstellungen';

  @override
  String get signUpTitle => 'Komm zu Moly';

  @override
  String get signInTitle => 'Schön, dass du da bist';

  @override
  String get emailLabel => 'E-Mail-Adresse';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Wir schicken dir einen 6-stelligen Code.';

  @override
  String get emailHelpMore => 'Kein Passwort nötig.';

  @override
  String get clear => 'Löschen';

  @override
  String get emailInvalid => 'Das sieht nicht nach einer E-Mail-Adresse aus.';

  @override
  String get sendCode => 'Code senden';

  @override
  String get codeTitle => 'Schau in deine E-Mails';

  @override
  String get codeHelp => 'Gib den 6-stelligen Code ein, gesendet an';

  @override
  String get codeMissing => 'Keinen Code bekommen?';

  @override
  String get codeResend => 'Code erneut senden';

  @override
  String get codeChangeEmail => 'E-Mail-Adresse ändern';

  @override
  String get nameTitle => 'Wie heißt du?';

  @override
  String get nameHelp => 'Wähle den Namen, den dein Schatz\nbei Moly sieht.';

  @override
  String get nameLabel => 'Vorname oder Kosename';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Du kannst ihn später ändern.';

  @override
  String get nameSubmit => 'Konto erstellen';

  @override
  String stepOf(int step, int count) {
    return '$step von $count';
  }

  @override
  String get codeLabel => 'Bestätigungscode';

  @override
  String get codeSubmit => 'E-Mail bestätigen';

  @override
  String get codeAgain => 'Neuen Code senden';

  @override
  String get codeResent => 'Ein neuer Code ist unterwegs';

  @override
  String get characterTitle => 'Dein kleines Ich';

  @override
  String get characterHint => 'So siehst du auf dem anderen Handy aus.';

  @override
  String get nicknameLabel => 'Kosename';

  @override
  String get nicknameMissing => 'Wie nennt dich dein Schatz?';

  @override
  String get optionBase => 'Figur';

  @override
  String get optionSkin => 'Haut';

  @override
  String get optionHairColor => 'Haare';

  @override
  String get optionOutfitColor => 'Outfit';

  @override
  String get outfitSets => 'Gemusterte Outfits';

  @override
  String get outfitSetsBody => 'Sie passen zu den Themen. Dein Schatz sieht, was du trägst.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number von $count';
  }

  @override
  String get characterSave => 'Das bin ich';

  @override
  String get pairTitle => 'Findet zueinander';

  @override
  String get pairBody => 'Moly ist nur für euch zwei. Zum Verbinden braucht es ein Ja von beiden.';

  @override
  String get pairCreate => 'Einladung erstellen';

  @override
  String get pairHaveCode => 'Ich habe einen Code';

  @override
  String get pairCodeLabel => 'Einladungscode';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Verbinden';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'Die letzte Verbindung ist auf diesem Handy beendet. Lass Moly offen, bis du online bist, damit sie für beide endet.';

  @override
  String get needsPartnerTitle => 'Erst fehlt noch dein Schatz';

  @override
  String get inviteTitle => 'Lade deinen Schatz ein';

  @override
  String get inviteBody => 'Teile diesen Code. Er gilt einmal, 15 Minuten lang.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Einladungscode $code';
  }

  @override
  String get inviteShare => 'Code teilen';

  @override
  String inviteShareText(String code) {
    return 'Ich habe ein kleines Ich für deinen Homescreen gemacht. Verbinden wir uns bei Moly? Mein Code ist $code';
  }

  @override
  String get inviteWaiting => 'Warten, bis der Code eingegeben ist …';

  @override
  String get inviteCancel => 'Einladung abbrechen';

  @override
  String get inviteClosedTitle => 'Diese Einladung ist zu';

  @override
  String get inviteClosedBody => 'Sie wurde benutzt, abgebrochen oder ist abgelaufen. Nichts wurde geteilt.';

  @override
  String get inviteFresh => 'Neu anfangen';

  @override
  String confirmTitle(String name) {
    return 'Mit $name verbinden?';
  }

  @override
  String get confirmBody =>
      'Ihr teilt eure Figuren, Momente und Antworten, und wann sie gesendet wurden. Wer auf ein Handy schaut, sieht vielleicht das Widget.';

  @override
  String get confirmNoLocation => 'Kein Standort, kein „zuletzt online“';

  @override
  String get confirmAnytime => 'Jederzeit trennbar';

  @override
  String get confirmYes => 'Bestätigen';

  @override
  String get confirmNo => 'Ablehnen';

  @override
  String confirmWaiting(String name) {
    return 'Du hast Ja gesagt. Warten auf $name …';
  }

  @override
  String get you => 'Du';

  @override
  String get togetherTitle => 'Jetzt seid ihr zu zweit!';

  @override
  String get togetherBody => 'Dieser kleine Fensterplatz gehört jetzt euch.';

  @override
  String get togetherHello => 'Erstes Hallo senden';

  @override
  String get statusAwake => 'Wach';

  @override
  String get statusSleeping => 'Schlafenszeit';

  @override
  String get statusBusy => 'Gerade beschäftigt';

  @override
  String get statusMissingYou => 'Du fehlst mir';

  @override
  String get statusFreeForCall => 'Zeit zum Telefonieren';

  @override
  String get statusUnknown => 'Teilt einen Moment';

  @override
  String get statusNone => 'Kein Moment geteilt';

  @override
  String get sayAwake => 'Bin wach!';

  @override
  String get saySleeping => 'Gute Nacht';

  @override
  String get sayBusy => 'Gerade beschäftigt';

  @override
  String get sayMissingYou => 'Du fehlst mir';

  @override
  String get sayFreeForCall => 'Telefonieren?';

  @override
  String get sayOnMyWay => 'Bin unterwegs!';

  @override
  String get sayTravelling => 'Bin auf Reisen';

  @override
  String get sayNeedHug => 'Umarmung, bitte';

  @override
  String get sayLoveYou => 'Ich liebe dich';

  @override
  String get sayEating => 'Bin beim Essen';

  @override
  String get sayNone => 'Noch keine Momente';

  @override
  String get sayHug => 'Umarmung für dich!';

  @override
  String get sayHi => 'Hallo!';

  @override
  String get sayKiss => 'Ein Kuss für dich!';

  @override
  String get sayMissYouToo => 'Du fehlst mir auch!';

  @override
  String get sayFreeNow => 'Hab jetzt Zeit!';

  @override
  String get gestureMissYouToo => 'Du fehlst mir auch';

  @override
  String get gestureHug => 'Umarmung';

  @override
  String get gestureHi => 'Hallo';

  @override
  String get gestureKiss => 'Kuss';

  @override
  String get gestureFreeNow => 'Jetzt Zeit';

  @override
  String get gestureBusyNow => 'Keine Zeit';

  @override
  String get sendMissYouToo => 'Du fehlst mir auch';

  @override
  String get sendHug => 'Umarmung senden';

  @override
  String get sendHi => 'Hallo sagen';

  @override
  String get sendKiss => 'Kuss senden';

  @override
  String get sendFreeNow => 'Jetzt habe ich Zeit';

  @override
  String get sendBusyNow => 'Gerade beschäftigt';

  @override
  String receivedMissYouToo(String name) {
    return '$name vermisst dich auch';
  }

  @override
  String receivedHi(String name) {
    return '$name sagt Hallo';
  }

  @override
  String receivedHug(String name) {
    return '$name schickt dir eine Umarmung';
  }

  @override
  String receivedKiss(String name) {
    return '$name schickt dir einen Kuss';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name hat jetzt Zeit';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name ist gerade beschäftigt';
  }

  @override
  String receivedUnknown(String name) {
    return '$name denkt an dich';
  }

  @override
  String until(String time) {
    return 'Bis $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Offline · zuletzt aktualisiert $time';
  }

  @override
  String sendLove(String name) {
    return 'Schick $name etwas Liebe';
  }

  @override
  String fromPartner(String name) {
    return 'Von $name';
  }

  @override
  String sentTo(String name) {
    return 'An $name gesendet';
  }

  @override
  String get editCharacter => 'Meine Figur bearbeiten';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Stunden', one: '1 Stunde');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count Min.';
  }

  @override
  String get pausedBanner => 'Teilen ist pausiert. In den Einstellungen geht es weiter.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Auf diesem Handy verbergen';

  @override
  String get settingsPrivacy => 'Teilen';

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
  String get settingsPause => 'Teilen pausieren';

  @override
  String get settingsPauseBody =>
      'Nimmt zurück, was du gerade teilst, und stoppt neue Momente. Dein Schatz sieht nur deine Figur.';

  @override
  String get settingsAccount => 'Konto';

  @override
  String disconnect(String name) {
    return 'Von $name trennen';
  }

  @override
  String disconnectTitle(String name) {
    return 'Von $name trennen?';
  }

  @override
  String get disconnectBody =>
      'Das Teilen endet für beide, geteilte Momente werden gelöscht. Das andere Handy zeigt vielleicht noch das letzte Bild. Für eine neue Verbindung braucht es wieder ein Ja von beiden.';

  @override
  String get disconnectYes => 'Trennen';

  @override
  String get logOut => 'Abmelden';

  @override
  String get deleteAccount => 'Mein Konto löschen';

  @override
  String get deleteTitle => 'Dein Konto löschen?';

  @override
  String get deleteBody =>
      'Eure Verbindung endet sofort für beide und du wirst überall abgemeldet. Nach 7 Tagen werden E-Mail-Adresse, Figur und alles andere gelöscht.\n\nAnders überlegt? Melde dich vorher wieder an, dann bleibt dein Konto. Verbinden müsst ihr euch neu.';

  @override
  String get deleteSendCode => 'Code per E-Mail senden';

  @override
  String get deleteCodeSent => 'Wir haben dir einen Code geschickt. Gib ihn ein, um dein Konto zu löschen.';

  @override
  String get deleteDone => 'Dein Konto wird in 7 Tagen gelöscht. Melde dich vorher an, um es zu behalten.';

  @override
  String get deleteCancelled => 'Schön, dass du da bist! Dein Konto bleibt.';

  @override
  String get errorOffline => 'Du bist wohl offline. Versuch es gleich nochmal.';

  @override
  String get errorNotSent => 'Teilen hat nicht geklappt. Nichts wurde gesendet, versuch es nochmal.';

  @override
  String get errorCode => 'Der Code ist falsch oder abgelaufen.';

  @override
  String get errorTooMany => 'Das waren viele Versuche. Warte ein paar Minuten.';

  @override
  String get errorSlow => 'Das dauert länger als sonst, schau in deine E-Mails';

  @override
  String get errorMail => 'Die E-Mail ging nicht raus. Versuch es bald nochmal.';

  @override
  String get errorInviteClosed => 'Dieser Code gilt nicht mehr. Bitte um einen neuen.';

  @override
  String get errorOwnInvite => 'Das ist dein eigener Code. Schick ihn deinem Schatz.';

  @override
  String get errorAlreadyPaired => 'Einer von euch ist schon mit jemandem verbunden.';

  @override
  String get errorPaused => 'Teilen ist pausiert. Setz es erst in den Einstellungen fort.';

  @override
  String get errorMomentPassed => 'Dieser Moment ist schon vorbei.';

  @override
  String get errorStatusChanged =>
      'Dein Moment wurde auf einem anderen Handy geändert. Schau nach und versuch es nochmal.';

  @override
  String get errorOther => 'Etwas ging schief. Versuch es nochmal.';

  @override
  String get welcomeTitle => 'Ein bisschen näher,\nauch in der Ferne.';

  @override
  String get welcomeBody => 'Schick ein leises „Du fehlst mir“ direkt auf den Homescreen deines Schatzes.';

  @override
  String get welcomeGuest => 'Erst mal umsehen';

  @override
  String get welcomeStart => 'Konto erstellen';

  @override
  String get welcomeHaveAccount => 'Schon ein Konto?';

  @override
  String get welcomeSignIn => 'Anmelden';

  @override
  String get tabHome => 'Start';

  @override
  String get tabWidgets => 'Widgets';

  @override
  String get tabPersonalize => 'Gestalten';

  @override
  String previewPartner(String name) {
    return '$name, dein Schatz in dieser Vorschau';
  }

  @override
  String previewWith(String name) {
    return 'Vorschau mit $name';
  }

  @override
  String get previewNote => 'Nichts wird gesendet.';

  @override
  String get previewNext => 'Anderes zeigen';

  @override
  String get previewConnect => 'Mit meinem Schatz verbinden';

  @override
  String get previewOnly => 'Nur Vorschau · Nichts gesendet';

  @override
  String get previewReset => 'Vorschau zurücksetzen';

  @override
  String get previewExit => 'Vorschau verlassen';

  @override
  String get previewSettings => 'Vorschau';

  @override
  String get previewHelp => 'Du siehst dich ohne Konto um. Was du ausprobierst, bleibt auf diesem Handy.';

  @override
  String get previewContinue => 'Weiter umsehen';

  @override
  String get needsPartnerBody =>
      'Dafür braucht es euch beide. Lade deinen Schatz ein, dann kommen Momente und Umarmungen von Handy zu Handy.';

  @override
  String get needsAccountTitle => 'Bereit für das Echte?';

  @override
  String get needsAccountBody =>
      'Erstelle ein Konto oder melde dich an, dann lade deinen Schatz ein. Aus der Vorschau wird nichts gesendet.';

  @override
  String get explore => 'Erst umsehen';

  @override
  String get keepLookTitle => 'Aussehen der Vorschau behalten?';

  @override
  String get keepLookBody => 'Du hast beim Umsehen Farben und ein Zimmer gewählt. Auch für dieses Konto nehmen?';

  @override
  String get keepLookYes => 'Behalten';

  @override
  String get keepLookNo => 'Neu beginnen';

  @override
  String get statusInMeeting => 'Im Meeting';

  @override
  String get statusStudying => 'Am Lernen';

  @override
  String get statusFocusing => 'Voll konzentriert';

  @override
  String get statusOnMyWay => 'Unterwegs';

  @override
  String get statusTravelling => 'Auf Reisen';

  @override
  String get statusTakingBreak => 'Mache Pause';

  @override
  String get statusNeedHug => 'Umarmung, bitte';

  @override
  String get statusThinkingOfYou => 'Denke an dich';

  @override
  String get statusLoveYou => 'Ich liebe dich';

  @override
  String get statusEating => 'Beim Essen';

  @override
  String get statusWorkingOut => 'Beim Sport';

  @override
  String get statusWatching => 'Schaue eine Serie';

  @override
  String get statusGaming => 'Beim Zocken';

  @override
  String get statusUnwell => 'Nicht ganz fit';

  @override
  String get agoNow => 'Gerade eben';

  @override
  String agoSeconds(int count) {
    return 'vor $count Sek.';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Min.', one: 'vor 1 Min.');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Std.', one: 'vor 1 Std.');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Gestern';

  @override
  String agoSecondsSpoken(int count) {
    return 'vor $count Sekunden';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Minuten', one: 'vor 1 Minute');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'vor $count Stunden', one: 'vor 1 Stunde');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'Noch $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'morgen $time';
  }

  @override
  String get momentsTitle => 'Momente';

  @override
  String get groupTogether => 'Zusammen';

  @override
  String get groupFocus => 'Fokus';

  @override
  String get groupDaily => 'Jeden Tag';

  @override
  String get yourMoment => 'Dein Moment';

  @override
  String get shareMoment => 'Teile einen Moment';

  @override
  String get firstMoment => 'Teile deinen ersten Moment';

  @override
  String get seeAll => 'Alle zeigen';

  @override
  String get shareMissingYou => 'Du fehlst mir';

  @override
  String get shareFreeForCall => 'Telefonieren?';

  @override
  String get shareSleeping => 'Gute Nacht';

  @override
  String get shareWatching => 'Serie';

  @override
  String get shareUnwell => 'Krank';

  @override
  String get nothingYet => 'Noch keine Momente';

  @override
  String minutesShort(int count) {
    return '$count Min.';
  }

  @override
  String hoursShort(int count) {
    return '$count Std.';
  }

  @override
  String get howLong => 'Wie lange?';

  @override
  String get untilWhen => 'Bis wann?';

  @override
  String get custom => 'Eigene';

  @override
  String get customMinutes => 'Minuten, von 5 bis 1440';

  @override
  String visibleTo(String time, String name) {
    return 'Bis $time · sichtbar für $name';
  }

  @override
  String get share => 'Teilen';

  @override
  String addMinutes(int count) {
    return '+$count Min.';
  }

  @override
  String get changeEnd => 'Ende ändern';

  @override
  String get endNow => 'Jetzt beenden';

  @override
  String replaceTitle(String moment) {
    return '„$moment“ ersetzen?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Du kannst immer einen Moment teilen. $name sieht dann „$next“.';
  }

  @override
  String get replaceYes => 'Ersetzen';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Moment beendet';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Jetzt bis $time';
  }

  @override
  String get widgetsTitle => 'Widgets';

  @override
  String widgetsBody(String name) {
    return '$name auf deinem Homescreen. Das Bild ändert sich, wenn dein Handy aktualisiert. Das kann dauern.';
  }

  @override
  String get widgetAdd => 'Widget hinzufügen';

  @override
  String get widgetCustomize => 'Widget gestalten';

  @override
  String get widgetLater => 'Vielleicht später';

  @override
  String get widgetSmall => 'Klein';

  @override
  String get widgetWide => 'Breit';

  @override
  String get widgetSize => 'Größe';

  @override
  String get widgetColor => 'Farbe';

  @override
  String get widgetSignature => 'Original';

  @override
  String get widgetMatchApp => 'Wie die App';

  @override
  String get widgetMatchMoment => 'Wie der Moment';

  @override
  String get widgetOnHome => 'Auf deinem Homescreen';

  @override
  String get widgetNew => 'Neues Widget';

  @override
  String get widgetDesign => 'Design';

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
  String get widgetApplied => 'Gespeichert. Dein Widget wird neu gezeichnet.';

  @override
  String get widgetAsked => 'Dein Handy fragt, ob es hinzugefügt werden soll.';

  @override
  String get widgetPlaced => 'Es ist auf deinem Homescreen';

  @override
  String get widgetManual =>
      '1. Halte eine freie Stelle auf dem Homescreen gedrückt.\n2. Tippe auf Widgets und such Moly.\n3. Zieh ein Widget dorthin, wo du es willst.\nDann wähle hier sein Design.';

  @override
  String get widgetManualIos =>
      'Deine Widgets sehen so aus, wie du hier wählst. Für ein einzelnes: gedrückt halten und auf Edit Widget tippen.';

  @override
  String get widgetManualTitle => 'Selbst hinzufügen';

  @override
  String get widgetName => 'Kosenamen zeigen';

  @override
  String get widgetDays => 'Jahrestag zeigen';

  @override
  String get widgetDaysBody => 'Auf dem breiten Widget';

  @override
  String get widgetCalm => 'Weniger Deko';

  @override
  String get widgetHideBody => 'Jedes Moly-Widget zeigt ein Herz statt deines Schatzes. Du teilst weiter wie immer.';

  @override
  String widgetHint(String name) {
    return '$name sehen, ohne Moly zu öffnen.';
  }

  @override
  String get designPinkHeart => 'Rosa Herz';

  @override
  String get designMoonlight => 'Mondlicht';

  @override
  String get designBloom => 'Blüte';

  @override
  String get designPostcard => 'Postkarte';

  @override
  String get designSimple => 'Schlicht';

  @override
  String get designWindowSeat => 'Fensterplatz';

  @override
  String get designLoveLetter => 'Liebesbrief';

  @override
  String get designStorybook => 'Märchenbuch';

  @override
  String get designHeartLocket => 'Herzmedaillon';

  @override
  String get designNightGarden => 'Nachtgarten';

  @override
  String get personalizeTitle => 'Mach es zu deinem';

  @override
  String get personalizeBody => 'Nur dieses Handy ändert sich. Dein Schatz behält den eigenen Look.';

  @override
  String get personalizeHint => 'Farben, Zimmer und Postkarten, nur für dieses Handy.';

  @override
  String get personalizeOpen => 'Gestalten';

  @override
  String get previewHome => 'Start';

  @override
  String get previewPostcard => 'Postkarte';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Themen';

  @override
  String get themeBlush => 'Rosé';

  @override
  String get themeLavender => 'Lavendel';

  @override
  String get themeSage => 'Salbei';

  @override
  String get themeMidnight => 'Mitternacht';

  @override
  String get themePicnic => 'Pfirsich-Picknick';

  @override
  String get themeCafe => 'Regen-Café';

  @override
  String get themeRose => 'Rosengarten';

  @override
  String get themeStarglow => 'Sternenglanz';

  @override
  String get themeCherry => 'Kirschblüte';

  @override
  String get themeOcean => 'Meeresbrise';

  @override
  String get themeAutumn => 'Herbstbriefe';

  @override
  String get themeWinter => 'Winterglanz';

  @override
  String get frames => 'Postkarten';

  @override
  String get framePaper => 'Papier';

  @override
  String get frameHeart => 'Herzen';

  @override
  String get framePearl => 'Perlen';

  @override
  String get frameRibbon => 'Schleife';

  @override
  String get brightness => 'Hell und dunkel';

  @override
  String get brightnessSystem => 'Wie mein Handy';

  @override
  String get brightnessLight => 'Hell';

  @override
  String get brightnessDark => 'Dunkel';

  @override
  String get rooms => 'Hintergründe';

  @override
  String get roomTheme => 'Zimmer zum Thema';

  @override
  String get roomDay => 'Abends Zimmer im Mondlicht';

  @override
  String get roomDayBody => 'Von 19 bis 6 Uhr, nach der Uhr dieses Handys.';

  @override
  String get accent => 'Eigene Farbe';

  @override
  String get accentNone => 'Farbe des Themas';

  @override
  String get accentUnfit => 'Diese Farbe wäre hier schwer zu lesen. Nimm eine dunklere oder hellere.';

  @override
  String get characters => 'Figuren';

  @override
  String get charactersBody => 'Dein kleines Ich. Dein Schatz sieht es.';

  @override
  String get shortcuts => 'Favoriten';

  @override
  String get shortcutsBody =>
      'Sie stehen auf der Startseite vorn. Ziehen zum Ordnen, nach links wischen zum Entfernen.';

  @override
  String get shortcutAdd => 'Favorit hinzufügen';

  @override
  String get shortcutChange => 'Favoriten ändern';

  @override
  String get shortcutRemove => 'Entfernen';

  @override
  String get shortcutPick => 'Wähle deine Favoriten';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count von $most Plätzen auf der Startseite';
  }

  @override
  String get ownTitle => 'Deine eigenen';

  @override
  String get ownNew => 'Neu';

  @override
  String get ownPage => 'Dein eigener Moment';

  @override
  String get ownPictures => 'Bilder';

  @override
  String get ownEmoji => 'Emojis';

  @override
  String get ownAnyEmoji => 'Ein anderes Emoji';

  @override
  String get ownHint => 'Am Kochen';

  @override
  String get ownMade => 'Auf der Startseite anheften oder umsortieren.';

  @override
  String get ownDeleteBody => 'Er verschwindet auch von deiner Startseite.';

  @override
  String get ownEdit => 'Moment bearbeiten';

  @override
  String get usualLength => 'Übliche Dauer';

  @override
  String get favoriteReply => 'Lieblingsantwort';

  @override
  String get favoriteReplyNone => 'Was gerade passt';

  @override
  String get presets => 'Meine Looks';

  @override
  String presetsBody(int count, int limit) {
    return '$count von $limit gespeichert';
  }

  @override
  String get presetSave => 'Diesen Look speichern';

  @override
  String get presetName => 'Name';

  @override
  String get presetRename => 'Umbenennen';

  @override
  String get presetDelete => 'Löschen';

  @override
  String presetOptions(String name) {
    return 'Optionen für $name';
  }

  @override
  String presetLimit(int limit) {
    return 'Du hast $limit gespeichert. Ein größerer Tarif hat Platz für mehr.';
  }

  @override
  String get presetReadOnly => 'Aus deinem früheren Tarif. Du kannst ihn nutzen oder löschen.';

  @override
  String get presetDeleteBody => 'Nur dieser gespeicherte Look geht. Moly bleibt, wie es ist.';

  @override
  String presetDeleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get schedule => 'Zeitplan';

  @override
  String scheduleBody(int count) {
    return 'Wechselt zu einer Uhrzeit zu einem gespeicherten Look. Bis zu $count.';
  }

  @override
  String get scheduleActive =>
      'Gerade wählt dein Zeitplan den Look. Was du hier anwendest, siehst du, wenn der Zeitplan leer ist.';

  @override
  String get scheduleAdd => 'Uhrzeit hinzufügen';

  @override
  String get scheduleNeedsPreset => 'Speichere erst einen Look';

  @override
  String get apply => 'Anwenden';

  @override
  String get applied => 'Auf diesem Handy gespeichert';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get resetTitle => 'Aussehen von Moly zurücksetzen?';

  @override
  String get resetBody => 'Farben, Zimmer, Postkarte und Favoriten sind wieder wie am Anfang. Deine Looks bleiben.';

  @override
  String includedIn(String plan) {
    return 'In $plan enthalten';
  }

  @override
  String lockedApply(String plan) {
    return 'Dieser Look nutzt etwas aus $plan. Du kannst ihn hier weiter ansehen.';
  }

  @override
  String get seePlans => 'Tarife ansehen';

  @override
  String get plans => 'Tarife';

  @override
  String get plansTitle => 'Wählt, was zu euch passt';

  @override
  String get plansBody => 'Alles, was euch verbindet, ist für beide kostenlos. Tarife bringen nur mehr zum Dekorieren.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Nichts zu zahlen';

  @override
  String get planFreeBody => 'Alle Momente, Timer, Antworten, Verbindung und Privatsphäre. Beide Bild-Widgets.';

  @override
  String get planMonthly => 'Monatlich';

  @override
  String get planYearly => 'Jährlich';

  @override
  String planInstead(String price, String before) {
    return '$price statt $before für zwölf einzelne Monate';
  }

  @override
  String planSave(int percent) {
    return '$percent % sparen';
  }

  @override
  String get planOnce => 'Einmal zahlen, behalten';

  @override
  String planOncePrice(String price) {
    return '$price einmalig';
  }

  @override
  String planPerMonth(String price) {
    return '$price im Monat';
  }

  @override
  String planPerYear(String price) {
    return '$price im Jahr';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets Widget-Designs, $themes Themen, $rooms Zimmer';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits passende Outfits, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(
      presets,
      locale: localeName,
      other: '$presets gespeicherte Looks',
      one: '1 gespeicherter Look',
    );
    return '$frames Postkarten, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Eigene Farbe und ein Zeitplan für deine Looks';

  @override
  String get planLifetime => 'Alles aus Pro, für immer';

  @override
  String get planCovers => 'Gilt für euch beide';

  @override
  String planAll(String plan) {
    return 'Alles aus $plan';
  }

  @override
  String planMoreThemes(int count) {
    return '$count weitere Themen, jedes mit eigenem Zimmer';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames weitere Postkarten und $outfits gemusterte Outfits';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count weitere Widget-Designs';
  }

  @override
  String planMorePresets(int count) {
    return 'Bis zu $count gespeicherte Looks';
  }

  @override
  String get planNoSubscription => 'Eine Zahlung, kein Abo';

  @override
  String get planWidgets => 'Widget-Designs';

  @override
  String get planCompare => 'Im Vergleich';

  @override
  String get planCompareNote => 'Lifetime hat alles, was Pro hat.';

  @override
  String get planRowMonth => 'Preis im Monat';

  @override
  String get planRowYear => 'Preis im Jahr';

  @override
  String get planRowMoments => 'Momente, Antworten, Verbindung';

  @override
  String get planRowWidgets => 'Widget-Designs';

  @override
  String get planRowThemes => 'Themen und Zimmer';

  @override
  String get planRowFrames => 'Postkarten';

  @override
  String get planRowPresets => 'Gespeicherte Looks';

  @override
  String get planHas => 'ja';

  @override
  String get planHasNot => 'nein';

  @override
  String get planOffShort => 'Noch nicht zu kaufen. Preise können sich ändern.';

  @override
  String get planOpenPersonalize => 'Unter „Gestalten“ probieren';

  @override
  String get planCurrent => 'Dein Tarif';

  @override
  String get planThroughPartner => 'Durch deinen Schatz enthalten';

  @override
  String get planPending => 'Dein Kauf wartet auf den Store.';

  @override
  String get planGrace => 'Der Store konnte nicht verlängern. Dein Tarif läuft weiter, während er es versucht.';

  @override
  String planCanceled(String date) {
    return 'Wird nicht verlängert. Deins bis $date.';
  }

  @override
  String planUntil(String date) {
    return 'Verlängert sich am $date.';
  }

  @override
  String get planEnded => 'Dein Tarif ist zu Ende. Deine Auswahl bleibt gespeichert und kommt beim Verlängern zurück.';

  @override
  String planBuy(String plan) {
    return '$plan holen';
  }

  @override
  String get planKeepFree => 'Bei Free bleiben';

  @override
  String get planOff => 'Noch nicht zu kaufen. Unter „Gestalten“ kannst du schon jeden Look ausprobieren.';

  @override
  String get planTest => 'Test-Shop. Kein echtes Geld.';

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
  String get planRestore => 'Käufe wiederherstellen';

  @override
  String get planRestored => 'Deine Käufe sind aktuell';

  @override
  String get planNothing => 'Kein Kauf für dieses Konto gefunden';

  @override
  String get planTerms =>
      'Abos verlängern sich, bis du sie im Store kündigst, mindestens einen Tag vor der nächsten Zahlung. Der Kauf gehört dir. Dein Schatz ist dabei, solange ihr verbunden seid.';

  @override
  String get planLifetimeNote => 'Schon ein Abo? Lifetime kündigt es nicht. Beende es bitte im Store.';

  @override
  String get planLifetimeRunning =>
      'Du hast ein laufendes Abo. Lifetime kündigt es nicht, beende es bitte auch im Store.';

  @override
  String get planNeedsAccount => 'Melde dich erst an, damit der Tarif dir gehört';

  @override
  String get planTestTitle => 'Testkauf';

  @override
  String planTestBody(String plan) {
    return 'Das ist ein Testserver. $plan wird ohne Bezahlung eingeschaltet.';
  }

  @override
  String get planPrivacy => 'Wir speichern einen Verweis auf deinen Kauf und sein Enddatum, keine Zahlungsdaten.';

  @override
  String get settingsAppearance => 'Aussehen und Widgets';

  @override
  String get settingsAccessibility =>
      'Schriftgröße, Kontrast und Bewegung folgen deinem Handy. Molys Farben bleiben in jedem Thema gut lesbar.';

  @override
  String get settingsLicences => 'Lizenzen';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get legalTerms => 'Nutzungsbedingungen';

  @override
  String get legalPrivacy => 'Datenschutz';

  @override
  String legalVersion(String date) {
    return 'Version vom $date';
  }

  @override
  String get legalKeep => 'Kopie sichern oder teilen';

  @override
  String get legalDraft => 'Das ist ein Entwurf. Die Angaben in doppelten Klammern fehlen noch.';

  @override
  String agreeTerms(int age, String terms) {
    return 'Ich bin mindestens $age Jahre alt und stimme den $terms zu.';
  }

  @override
  String get agreeMissing => 'Setz den Haken, um weiterzumachen';

  @override
  String get settingsAbout => 'Über Moly';

  @override
  String get language => 'Sprache';

  @override
  String get legalEnglish => 'Diesen Text gibt es nur auf Englisch.';

  @override
  String get guide => 'So geht Moly';

  @override
  String get guideSkip => 'Überspringen';

  @override
  String get guideNext => 'Weiter';

  @override
  String get guideHow => 'Zeig mir wie';

  @override
  String get guideOpen => 'Widgets öffnen';

  @override
  String get guideShareBody => 'Ein Tippen zeigt deinem Schatz, wie es dir geht.';

  @override
  String get guideLove => 'Schick etwas Liebe';

  @override
  String get guideLoveBody => 'Eine Umarmung, ein Kuss oder nur ein Hallo.';

  @override
  String get guideHold => 'Gedrückt halten';

  @override
  String get guideHoldBody => 'Eine freie Stelle auf deinem Homescreen.';

  @override
  String get guideEdit => 'Tippe auf den Pinsel';

  @override
  String get guideEditBody => 'Auf manchen iPhones steht dort Edit.';

  @override
  String get guideMenu => 'Tippe auf Add Widget';

  @override
  String get guideMenuBody => 'Es ist das Erste in der Liste.';

  @override
  String get guideFind => 'Such nach Moly';

  @override
  String get guideFindBody => 'Gib den Namen ein und tippe darauf.';

  @override
  String get guideSize => 'Wähle eine Größe';

  @override
  String get guideSizeBody => 'Wische, dann tippe auf Add Widget.';

  @override
  String get guideAdd => '„Widget hinzufügen“';

  @override
  String get guideAddBody => 'In Moly, auf der Seite Widgets.';

  @override
  String get guideAsk => 'Zum Startbildschirm';

  @override
  String get guideAskBody => 'Dein Handy fragt einmal. Das war’s.';

  @override
  String get errorPlan => 'Das ist nicht in deinem Tarif.';

  @override
  String get togetherFor => 'Zusammen seit';

  @override
  String get togetherSinceToday => 'Zusammen seit heute';

  @override
  String get today => 'heute';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Tagen', one: '1 Tag');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Jahren', one: '1 Jahr');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days T.';
  }

  @override
  String yearsShort(int years) {
    return '$years J.';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years J. $days T.';
  }

  @override
  String get anniversaryAdd => 'Jahrestag hinzufügen';

  @override
  String get anniversaryChange => 'Tag ändern';

  @override
  String get anniversaryToday => 'Alles Gute zum Jahrestag';

  @override
  String get anniversaryTitle => 'Wann habt ihr euch getroffen?';

  @override
  String anniversarySaved(String name) {
    return 'Für dich und $name gespeichert';
  }

  @override
  String get anniversaryRemoved => 'Der Jahrestag ist entfernt';

  @override
  String get remove => 'Entfernen';

  @override
  String get save => 'Speichern';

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
  String get errorLimit => 'Ein Moment kann höchstens 24 Stunden dauern.';

  @override
  String get errorEnd => 'Diese Zeit ist schon vorbei.';

  @override
  String get errorBillingOff => 'Kaufen ist noch nicht eingeschaltet.';

  @override
  String get errorPurchase => 'Wir konnten den Kauf nicht bestätigen. Nichts hat sich geändert.';

  @override
  String get widgetDescription =>
      'Die Figur deines Schatzes und der geteilte Moment. Ändert sich, wenn dein Handy aktualisiert.';

  @override
  String get widgetOpen => 'Moly öffnen';

  @override
  String get hugSent => 'Umarmung gesendet';

  @override
  String get hiSent => 'Hallo gesendet';

  @override
  String sharedAt(String time) {
    return 'Geteilt um $time';
  }

  @override
  String togetherDays(int days) {
    return '$days Tage zusammen';
  }

  @override
  String togetherYears(int years) {
    return '$years Jahre zusammen';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '$years Jahre und $days Tage zusammen';
  }

  @override
  String get agoAfter => '';

  @override
  String get widgetAsChosen => 'Wie in Moly gewählt';

  @override
  String get widgetLook => 'Aussehen';

  @override
  String get widgetLookBody => 'Wähle Design und Farben für dieses Widget.';
}
