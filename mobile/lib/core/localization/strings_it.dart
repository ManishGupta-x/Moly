// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class StringsIt extends Strings {
  StringsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Piccoli momenti d’amore.';

  @override
  String get retry => 'Riprova';

  @override
  String get cancel => 'Annulla';

  @override
  String get back => 'Indietro';

  @override
  String get done => 'Fatto';

  @override
  String get settings => 'Impostazioni';

  @override
  String get signUpTitle => 'Entra in Moly';

  @override
  String get signInTitle => 'È bello rivederti';

  @override
  String get emailLabel => 'Indirizzo email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Ti mandiamo un codice di 6 cifre.';

  @override
  String get emailHelpMore => 'Non serve una password.';

  @override
  String get clear => 'Cancella';

  @override
  String get emailInvalid => 'Questo non sembra un indirizzo email.';

  @override
  String get sendCode => 'Invia codice';

  @override
  String get codeTitle => 'Guarda le tue email';

  @override
  String get codeHelp => 'Scrivi il codice di 6 cifre inviato a';

  @override
  String get codeMissing => 'Non hai ricevuto il codice?';

  @override
  String get codeResend => 'Invia di nuovo';

  @override
  String get codeChangeEmail => 'Cambia email';

  @override
  String get nameTitle => 'Come ti chiami?';

  @override
  String get nameHelp => 'Scegli il nome che la tua metà\nvedrà su Moly.';

  @override
  String get nameLabel => 'Nome o soprannome';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Puoi cambiarlo dopo.';

  @override
  String get nameSubmit => 'Crea account';

  @override
  String stepOf(int step, int count) {
    return '$step di $count';
  }

  @override
  String get codeLabel => 'Codice di verifica';

  @override
  String get codeSubmit => 'Verifica email';

  @override
  String get codeAgain => 'Invia un nuovo codice';

  @override
  String get codeResent => 'Un nuovo codice è in arrivo';

  @override
  String get characterTitle => 'Il tuo mini te';

  @override
  String get characterHint => 'Così ti vedrà la tua metà sul telefono.';

  @override
  String get nicknameLabel => 'Soprannome';

  @override
  String get nicknameMissing => 'Come ti chiama la tua metà?';

  @override
  String get optionBase => 'Personaggio';

  @override
  String get optionSkin => 'Pelle';

  @override
  String get optionHairColor => 'Capelli';

  @override
  String get optionOutfitColor => 'Vestiti';

  @override
  String get outfitSets => 'Vestiti a fantasia';

  @override
  String get outfitSetsBody => 'Si abbinano ai temi. La tua metà vede cosa indossi.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number di $count';
  }

  @override
  String get characterSave => 'Ecco, così';

  @override
  String get pairTitle => 'Trovatevi';

  @override
  String get pairBody => 'Moly è solo per voi due. Per collegarsi serve un sì da entrambe le parti.';

  @override
  String get pairCreate => 'Crea un invito';

  @override
  String get pairHaveCode => 'Ho un codice';

  @override
  String get pairCodeLabel => 'Codice d’invito';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Collega';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'L’ultimo collegamento è finito su questo telefono. Tieni Moly aperto finché c’è rete, così finisce per entrambi.';

  @override
  String get needsPartnerTitle => 'Prima serve la tua metà';

  @override
  String get inviteTitle => 'Invita la tua metà';

  @override
  String get inviteBody => 'Condividi questo codice. Vale una volta, per 15 minuti.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Codice d’invito $code';
  }

  @override
  String get inviteShare => 'Condividi il codice';

  @override
  String inviteShareText(String code) {
    return 'Ho fatto un mini me per la tua schermata Home. Ci colleghiamo su Moly? Il mio codice è $code';
  }

  @override
  String get inviteWaiting => 'In attesa che inserisca il codice…';

  @override
  String get inviteCancel => 'Annulla invito';

  @override
  String get inviteClosedTitle => 'Questo invito è chiuso';

  @override
  String get inviteClosedBody => 'È stato usato, annullato o è scaduto. Non è stato condiviso nulla.';

  @override
  String get inviteFresh => 'Ricomincia';

  @override
  String confirmTitle(String name) {
    return 'Collegarti con $name?';
  }

  @override
  String get confirmBody =>
      'Condividerete personaggi, momenti e risposte, e quando li avete inviati. Chi guarda un telefono può vedere il suo widget.';

  @override
  String get confirmNoLocation => 'Niente posizione, niente “ultimo accesso”';

  @override
  String get confirmAnytime => 'Ti scolleghi quando vuoi';

  @override
  String get confirmYes => 'Conferma';

  @override
  String get confirmNo => 'Rifiuta';

  @override
  String confirmWaiting(String name) {
    return 'Hai detto sì. In attesa di $name…';
  }

  @override
  String get you => 'Tu';

  @override
  String get togetherTitle => 'Ora siete in due!';

  @override
  String get togetherBody => 'Questo angolino alla finestra ora è vostro.';

  @override
  String get togetherHello => 'Manda il primo ciao';

  @override
  String get statusAwake => 'In piedi';

  @override
  String get statusSleeping => 'A letto';

  @override
  String get statusBusy => 'Ora non posso';

  @override
  String get statusMissingYou => 'Mi manchi';

  @override
  String get statusFreeForCall => 'Posso parlare';

  @override
  String get statusUnknown => 'Un momento';

  @override
  String get statusNone => 'Nessun momento condiviso';

  @override
  String get sayAwake => 'Già in piedi!';

  @override
  String get saySleeping => 'Buonanotte';

  @override
  String get sayBusy => 'Ora non posso';

  @override
  String get sayMissingYou => 'Mi manchi';

  @override
  String get sayFreeForCall => 'Ci sentiamo?';

  @override
  String get sayOnMyWay => 'Sto arrivando!';

  @override
  String get sayTravelling => 'Sono in viaggio';

  @override
  String get sayNeedHug => 'Abbracciami';

  @override
  String get sayLoveYou => 'Ti amo';

  @override
  String get sayEating => 'Sto mangiando';

  @override
  String get sayNone => 'Ancora nulla';

  @override
  String get sayHug => 'Abbraccio per te!';

  @override
  String get sayHi => 'Ciao!';

  @override
  String get sayKiss => 'Un bacio per te!';

  @override
  String get sayMissYouToo => 'Mi manchi anche tu!';

  @override
  String get sayFreeNow => 'Ora posso parlare!';

  @override
  String get gestureMissYouToo => 'Mi manchi anche tu';

  @override
  String get gestureHug => 'Abbraccio';

  @override
  String get gestureHi => 'Ciao';

  @override
  String get gestureKiss => 'Bacio';

  @override
  String get gestureFreeNow => 'Ora posso';

  @override
  String get gestureBusyNow => 'Ora no';

  @override
  String get sendMissYouToo => 'Mi manchi anche tu';

  @override
  String get sendHug => 'Manda abbraccio';

  @override
  String get sendHi => 'Di’ ciao';

  @override
  String get sendKiss => 'Manda un bacio';

  @override
  String get sendFreeNow => 'Ora posso parlare';

  @override
  String get sendBusyNow => 'Ora non posso';

  @override
  String receivedMissYouToo(String name) {
    return 'Manchi anche a $name';
  }

  @override
  String receivedHi(String name) {
    return '$name ti saluta';
  }

  @override
  String receivedHug(String name) {
    return '$name ti manda un abbraccio';
  }

  @override
  String receivedKiss(String name) {
    return '$name ti manda un bacio';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name ora può parlare';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name ora non può';
  }

  @override
  String receivedUnknown(String name) {
    return '$name ti pensa';
  }

  @override
  String until(String time) {
    return 'Fino alle $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Offline · aggiornato $time';
  }

  @override
  String sendLove(String name) {
    return 'Manda amore a $name';
  }

  @override
  String fromPartner(String name) {
    return 'Da $name';
  }

  @override
  String sentTo(String name) {
    return 'Inviato a $name';
  }

  @override
  String get editCharacter => 'Modifica il mio personaggio';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ore', one: '1 ora');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get pausedBanner => 'La condivisione è in pausa. Riprendila nelle Impostazioni.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Nascondi su questo telefono';

  @override
  String get settingsPrivacy => 'Condivisione';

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
  String get settingsPause => 'Metti in pausa';

  @override
  String get settingsPauseBody =>
      'Ritira ciò che condividi ora e ferma i nuovi momenti. La tua metà vede solo il tuo personaggio.';

  @override
  String get settingsAccount => 'Account';

  @override
  String disconnect(String name) {
    return 'Scollega da $name';
  }

  @override
  String disconnectTitle(String name) {
    return 'Scollegarti da $name?';
  }

  @override
  String get disconnectBody =>
      'La condivisione finisce per entrambi e i momenti vengono cancellati. L’altro telefono può mostrare l’ultima immagine finché non si aggiorna. Per ricollegarsi serve un nuovo sì da entrambe le parti.';

  @override
  String get disconnectYes => 'Scollega';

  @override
  String get logOut => 'Esci';

  @override
  String get deleteAccount => 'Elimina il mio account';

  @override
  String get deleteTitle => 'Eliminare il tuo account?';

  @override
  String get deleteBody =>
      'Il collegamento finisce subito per entrambi ed esci da tutti i dispositivi. Dopo 7 giorni il tuo indirizzo email, il personaggio e tutto il resto vengono cancellati.\n\nHai cambiato idea? Accedi prima di allora e l’account resta. Dovrete collegarvi di nuovo.';

  @override
  String get deleteSendCode => 'Mandami un codice';

  @override
  String get deleteCodeSent => 'Abbiamo inviato un codice alla tua email. Inseriscilo per eliminare l’account.';

  @override
  String get deleteDone => 'Il tuo account sarà cancellato tra 7 giorni. Accedi prima per tenerlo.';

  @override
  String get deleteCancelled => 'È bello rivederti! Il tuo account resta.';

  @override
  String get errorOffline => 'Sembra che tu non abbia rete. Riprova tra poco.';

  @override
  String get errorNotSent => 'Condivisione non riuscita. Non è stato inviato nulla, riprova.';

  @override
  String get errorCode => 'Il codice è sbagliato o scaduto.';

  @override
  String get errorTooMany => 'Troppi tentativi. Aspetta qualche minuto.';

  @override
  String get errorSlow => 'Ci vuole più del solito, guarda le tue email';

  @override
  String get errorMail => 'Non siamo riusciti a inviare l’email. Riprova tra poco.';

  @override
  String get errorInviteClosed => 'Quel codice non funziona più. Chiedine uno nuovo.';

  @override
  String get errorOwnInvite => 'È il tuo codice. Mandalo alla tua metà.';

  @override
  String get errorAlreadyPaired => 'Qualcuno di voi due è già in coppia su Moly.';

  @override
  String get errorPaused => 'La condivisione è in pausa. Riprendila prima nelle Impostazioni.';

  @override
  String get errorMomentPassed => 'Quel momento è già passato.';

  @override
  String get errorStatusChanged => 'Il tuo momento è cambiato su un altro telefono. Guarda e riprova.';

  @override
  String get errorOther => 'Qualcosa è andato storto. Riprova.';

  @override
  String get welcomeTitle => 'Un po’ più vicini,\nanche a distanza.';

  @override
  String get welcomeBody => 'Manda un tenero “mi manchi” dritto sulla schermata Home della tua metà.';

  @override
  String get welcomeGuest => 'Entra come ospite';

  @override
  String get welcomeStart => 'Crea account';

  @override
  String get welcomeHaveAccount => 'Hai già un account?';

  @override
  String get welcomeSignIn => 'Accedi';

  @override
  String get tabHome => 'Home';

  @override
  String get tabWidgets => 'Widget';

  @override
  String get tabPersonalize => 'Personalizza';

  @override
  String previewPartner(String name) {
    return '$name, la tua metà in questa anteprima';
  }

  @override
  String previewWith(String name) {
    return 'Anteprima con $name';
  }

  @override
  String get previewNote => 'Non viene inviato nulla.';

  @override
  String get previewNext => 'Mostrane un altro';

  @override
  String get previewConnect => 'Collegati alla tua metà';

  @override
  String get previewOnly => 'Solo anteprima · Nulla inviato';

  @override
  String get previewReset => 'Reimposta anteprima';

  @override
  String get previewExit => 'Esci dall’anteprima';

  @override
  String get previewSettings => 'Anteprima';

  @override
  String get previewHelp => 'Stai guardando senza account. Ciò che provi resta su questo telefono.';

  @override
  String get previewContinue => 'Continua a guardare';

  @override
  String get needsPartnerBody =>
      'Qui servite entrambi. Invita la tua metà, e momenti e abbracci andranno da un telefono all’altro.';

  @override
  String get needsAccountTitle => 'Si fa sul serio?';

  @override
  String get needsAccountBody =>
      'Crea un account o accedi, poi invita la tua metà. Dell’anteprima non viene inviato nulla.';

  @override
  String get explore => 'Prima guardo';

  @override
  String get keepLookTitle => 'Tenere lo stile dell’anteprima?';

  @override
  String get keepLookBody => 'Hai scelto colori e una stanza mentre guardavi. Li usiamo anche per questo account?';

  @override
  String get keepLookYes => 'Tienili';

  @override
  String get keepLookNo => 'Ricomincia da zero';

  @override
  String get statusInMeeting => 'In riunione';

  @override
  String get statusStudying => 'Sto studiando';

  @override
  String get statusFocusing => 'Concentrazione';

  @override
  String get statusOnMyWay => 'In arrivo';

  @override
  String get statusTravelling => 'In viaggio';

  @override
  String get statusTakingBreak => 'In pausa';

  @override
  String get statusNeedHug => 'Abbracciami';

  @override
  String get statusThinkingOfYou => 'Ti penso';

  @override
  String get statusLoveYou => 'Ti amo';

  @override
  String get statusEating => 'Sto mangiando';

  @override
  String get statusWorkingOut => 'In allenamento';

  @override
  String get statusWatching => 'Guardo una serie';

  @override
  String get statusGaming => 'Sto giocando';

  @override
  String get statusUnwell => 'Non sto bene';

  @override
  String get agoNow => 'Proprio ora';

  @override
  String agoSeconds(int count) {
    return '$count s fa';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count min fa', one: '1 min fa');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count h fa', one: '1 h fa');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Ieri';

  @override
  String agoSecondsSpoken(int count) {
    return '$count secondi fa';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minuti fa', one: '1 minuto fa');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ore fa', one: '1 ora fa');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'Ancora $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'domani $time';
  }

  @override
  String get momentsTitle => 'Momenti';

  @override
  String get groupTogether => 'Insieme';

  @override
  String get groupFocus => 'Concentrazione';

  @override
  String get groupDaily => 'Ogni giorno';

  @override
  String get yourMoment => 'Il tuo momento';

  @override
  String get shareMoment => 'Condividi un momento';

  @override
  String get firstMoment => 'Condividi il primo momento';

  @override
  String get seeAll => 'Vedi tutti';

  @override
  String get shareMissingYou => 'Mi manchi';

  @override
  String get shareFreeForCall => 'Ci sentiamo?';

  @override
  String get shareSleeping => 'Buonanotte';

  @override
  String get shareWatching => 'Una serie';

  @override
  String get shareUnwell => 'Sto male';

  @override
  String get nothingYet => 'Ancora nulla';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String get howLong => 'Per quanto?';

  @override
  String get untilWhen => 'Fino a quando?';

  @override
  String get custom => 'Altro';

  @override
  String get customMinutes => 'Minuti, da 5 a 1440';

  @override
  String visibleTo(String time, String name) {
    return 'Fino alle $time · visibile a $name';
  }

  @override
  String get share => 'Condividi';

  @override
  String addMinutes(int count) {
    return '+$count min';
  }

  @override
  String get changeEnd => 'Cambia l’ora di fine';

  @override
  String get endNow => 'Termina ora';

  @override
  String replaceTitle(String moment) {
    return 'Sostituire “$moment”?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Si condivide un momento alla volta. $name vedrà “$next” al suo posto.';
  }

  @override
  String get replaceYes => 'Sostituisci';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Momento finito';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Ora fino alle $time';
  }

  @override
  String get widgetsTitle => 'Widget';

  @override
  String widgetsBody(String name) {
    return '$name sulla tua schermata Home. L’immagine cambia quando il telefono si aggiorna, e può volerci un po’.';
  }

  @override
  String get widgetAdd => 'Aggiungi widget';

  @override
  String get widgetCustomize => 'Personalizza widget';

  @override
  String get widgetLater => 'Magari dopo';

  @override
  String get widgetSmall => 'Piccolo';

  @override
  String get widgetWide => 'Largo';

  @override
  String get widgetSize => 'Dimensione';

  @override
  String get widgetColor => 'Colore';

  @override
  String get widgetSignature => 'Originale';

  @override
  String get widgetMatchApp => 'Come l’app';

  @override
  String get widgetMatchMoment => 'Come il momento';

  @override
  String get widgetOnHome => 'Sulla tua schermata Home';

  @override
  String get widgetNew => 'Nuovo widget';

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
  String get widgetApplied => 'Salvato. Il widget viene ridisegnato.';

  @override
  String get widgetAsked => 'Il telefono chiede se aggiungerlo.';

  @override
  String get widgetPlaced => 'È sulla tua schermata Home';

  @override
  String get widgetManual =>
      '1. Tieni premuto un punto vuoto della schermata Home.\n2. Tocca Widget e cerca Moly.\n3. Trascina un widget dove vuoi.\nPoi scegli qui il suo design.';

  @override
  String get widgetManualIos =>
      'I tuoi widget hanno lo stile scelto qui. Per cambiarne solo uno, tienilo premuto e tocca Edit Widget.';

  @override
  String get widgetManualTitle => 'Aggiungilo tu';

  @override
  String get widgetName => 'Mostra soprannome';

  @override
  String get widgetDays => 'Mostra anniversario';

  @override
  String get widgetDaysBody => 'Sul widget largo';

  @override
  String get widgetCalm => 'Meno decorazioni';

  @override
  String get widgetHideBody =>
      'Ogni widget di Moly mostra un cuore al posto della tua metà. Continui a condividere come sempre.';

  @override
  String widgetHint(String name) {
    return 'Vedi $name senza aprire Moly.';
  }

  @override
  String get designPinkHeart => 'Cuore rosa';

  @override
  String get designMoonlight => 'Chiaro di luna';

  @override
  String get designBloom => 'In fiore';

  @override
  String get designPostcard => 'Cartolina';

  @override
  String get designSimple => 'Semplice';

  @override
  String get designWindowSeat => 'Alla finestra';

  @override
  String get designLoveLetter => 'Lettera d’amore';

  @override
  String get designStorybook => 'Libro di fiabe';

  @override
  String get designHeartLocket => 'Medaglione';

  @override
  String get designNightGarden => 'Giardino di notte';

  @override
  String get personalizeTitle => 'Rendilo tuo';

  @override
  String get personalizeBody => 'Cambia solo questo telefono. La tua metà tiene il suo stile.';

  @override
  String get personalizeHint => 'Colori, stanze e cartoline, solo per questo telefono.';

  @override
  String get personalizeOpen => 'Personalizza';

  @override
  String get previewHome => 'Home';

  @override
  String get previewPostcard => 'Cartolina';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Temi';

  @override
  String get themeBlush => 'Blush';

  @override
  String get themeLavender => 'Lavanda';

  @override
  String get themeSage => 'Salvia';

  @override
  String get themeMidnight => 'Mezzanotte';

  @override
  String get themePicnic => 'Picnic alla pesca';

  @override
  String get themeCafe => 'Pioggia al caffè';

  @override
  String get themeRose => 'Roseto';

  @override
  String get themeStarglow => 'Luce di stelle';

  @override
  String get themeCherry => 'Fior di ciliegio';

  @override
  String get themeOcean => 'Brezza marina';

  @override
  String get themeAutumn => 'Lettere d’autunno';

  @override
  String get themeWinter => 'Luce d’inverno';

  @override
  String get frames => 'Cartoline';

  @override
  String get framePaper => 'Carta';

  @override
  String get frameHeart => 'Cuori';

  @override
  String get framePearl => 'Perle';

  @override
  String get frameRibbon => 'Fiocco';

  @override
  String get brightness => 'Chiaro e scuro';

  @override
  String get brightnessSystem => 'Come il telefono';

  @override
  String get brightnessLight => 'Chiaro';

  @override
  String get brightnessDark => 'Scuro';

  @override
  String get rooms => 'Sfondi';

  @override
  String get roomTheme => 'Stanza del tema';

  @override
  String get roomDay => 'Di sera la stanza al chiaro di luna';

  @override
  String get roomDayBody => 'Dalle 19 alle 6, secondo l’orologio di questo telefono.';

  @override
  String get accent => 'Colore personale';

  @override
  String get accentNone => 'Colore del tema';

  @override
  String get accentUnfit => 'Qui questo colore si leggerebbe male. Provane uno più scuro o più chiaro.';

  @override
  String get characters => 'Personaggi';

  @override
  String get charactersBody => 'Il tuo mini te. La tua metà lo vede.';

  @override
  String get shortcuts => 'Scorciatoie';

  @override
  String get shortcutsBody => 'Sono le prime nella Home. Trascina per ordinare, scorri a sinistra per togliere.';

  @override
  String get shortcutAdd => 'Aggiungi scorciatoia';

  @override
  String get shortcutChange => 'Cambia scorciatoie';

  @override
  String get shortcutRemove => 'Togli';

  @override
  String get shortcutPick => 'Scegli i tuoi preferiti';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count di $most posti nella Home';
  }

  @override
  String get ownTitle => 'I tuoi';

  @override
  String get ownNew => 'Nuovo';

  @override
  String get ownPage => 'Un momento tutto tuo';

  @override
  String get ownPictures => 'Disegni';

  @override
  String get ownEmoji => 'Emoji';

  @override
  String get ownAnyEmoji => 'Un’altra emoji';

  @override
  String get ownHint => 'In cucina';

  @override
  String get ownMade => 'Fissalo nella Home o cambia l’ordine.';

  @override
  String get ownDeleteBody => 'Sparisce anche dalla tua Home.';

  @override
  String get ownEdit => 'Modifica momento';

  @override
  String get usualLength => 'Durata abituale';

  @override
  String get favoriteReply => 'Risposta preferita';

  @override
  String get favoriteReplyNone => 'Quella che ci sta bene';

  @override
  String get presets => 'I miei stili';

  @override
  String presetsBody(int count, int limit) {
    return '$count di $limit salvati';
  }

  @override
  String get presetSave => 'Salva questo stile';

  @override
  String get presetName => 'Nome';

  @override
  String get presetRename => 'Rinomina';

  @override
  String get presetDelete => 'Elimina';

  @override
  String presetOptions(String name) {
    return 'Opzioni per $name';
  }

  @override
  String presetLimit(int limit) {
    return 'Ne hai salvati $limit. Un piano più grande ha posto per altri.';
  }

  @override
  String get presetReadOnly => 'Dal tuo piano precedente. Puoi usarlo o eliminarlo.';

  @override
  String get presetDeleteBody => 'Sparisce solo questo stile salvato. Moly resta com’è.';

  @override
  String presetDeleteTitle(String name) {
    return 'Eliminare “$name”?';
  }

  @override
  String get schedule => 'Orari';

  @override
  String scheduleBody(int count) {
    return 'Passa a uno stile salvato a una certa ora. Fino a $count.';
  }

  @override
  String get scheduleActive =>
      'Ora sono i tuoi orari a scegliere lo stile. Ciò che applichi qui si vedrà quando gli orari saranno vuoti.';

  @override
  String get scheduleAdd => 'Aggiungi un orario';

  @override
  String get scheduleNeedsPreset => 'Prima salva uno stile';

  @override
  String get apply => 'Applica';

  @override
  String get applied => 'Salvato su questo telefono';

  @override
  String get reset => 'Reimposta';

  @override
  String get resetTitle => 'Reimpostare lo stile di Moly?';

  @override
  String get resetBody => 'Colori, stanza, cartolina e scorciatoie tornano all’inizio. I tuoi stili salvati restano.';

  @override
  String includedIn(String plan) {
    return 'Incluso in $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'Questo stile usa qualcosa di $plan. Puoi continuare a guardarlo qui.';
  }

  @override
  String get seePlans => 'Vedi i piani';

  @override
  String get plans => 'Piani';

  @override
  String get plansTitle => 'Scegliete quello giusto per voi';

  @override
  String get plansBody =>
      'Tutto ciò che vi unisce è gratis per entrambi. I piani aggiungono solo altri modi di decorare.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Niente da pagare';

  @override
  String get planFreeBody => 'Tutti i momenti, timer, risposte, collegamento e privacy. Entrambi i widget illustrati.';

  @override
  String get planMonthly => 'Mensile';

  @override
  String get planYearly => 'Annuale';

  @override
  String planInstead(String price, String before) {
    return '$price, invece di $before per dodici mesi singoli';
  }

  @override
  String planSave(int percent) {
    return 'Risparmia il $percent%';
  }

  @override
  String get planOnce => 'Paghi una volta, è tuo';

  @override
  String planOncePrice(String price) {
    return '$price una volta';
  }

  @override
  String planPerMonth(String price) {
    return '$price al mese';
  }

  @override
  String planPerYear(String price) {
    return '$price all’anno';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets design di widget, $themes temi, $rooms stanze';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits vestiti abbinati, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(
      presets,
      locale: localeName,
      other: '$presets stili salvati',
      one: '1 stile salvato',
    );
    return '$frames cartoline, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Colore personale e orari per i tuoi stili';

  @override
  String get planLifetime => 'Tutto di Pro, per sempre';

  @override
  String get planCovers => 'Vale per entrambi';

  @override
  String planAll(String plan) {
    return 'Tutto di $plan';
  }

  @override
  String planMoreThemes(int count) {
    return 'Altri $count temi, ognuno con la sua stanza';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return 'Altre $frames cartoline e $outfits vestiti a fantasia';
  }

  @override
  String planMoreWidgets(int count) {
    return 'Altri $count design di widget';
  }

  @override
  String planMorePresets(int count) {
    return 'Fino a $count stili salvati';
  }

  @override
  String get planNoSubscription => 'Un solo pagamento, nessun abbonamento';

  @override
  String get planWidgets => 'Design di widget';

  @override
  String get planCompare => 'A confronto';

  @override
  String get planCompareNote => 'Lifetime ha tutto quello che ha Pro.';

  @override
  String get planRowMonth => 'Prezzo al mese';

  @override
  String get planRowYear => 'Prezzo all’anno';

  @override
  String get planRowMoments => 'Momenti, risposte e collegamento';

  @override
  String get planRowWidgets => 'Design di widget';

  @override
  String get planRowThemes => 'Temi e stanze';

  @override
  String get planRowFrames => 'Cartoline';

  @override
  String get planRowPresets => 'Stili salvati';

  @override
  String get planHas => 'sì';

  @override
  String get planHasNot => 'no';

  @override
  String get planOffShort => 'Non ancora in vendita. I prezzi possono cambiare.';

  @override
  String get planOpenPersonalize => 'Provalo in Personalizza';

  @override
  String get planCurrent => 'Il tuo piano';

  @override
  String get planThroughPartner => 'Incluso grazie alla tua metà';

  @override
  String get planPending => 'Il tuo acquisto aspetta lo store.';

  @override
  String get planGrace => 'Lo store non è riuscito a rinnovare. Il piano continua mentre riprova.';

  @override
  String planCanceled(String date) {
    return 'Non si rinnova. È tuo fino al $date.';
  }

  @override
  String planUntil(String date) {
    return 'Si rinnova il $date.';
  }

  @override
  String get planEnded => 'Il tuo piano è finito. Le tue scelte restano salvate e tornano se rinnovi.';

  @override
  String planBuy(String plan) {
    return 'Prendi $plan';
  }

  @override
  String get planKeepFree => 'Resta con Free';

  @override
  String get planOff => 'Non ancora in vendita. Puoi già provare ogni stile in Personalizza.';

  @override
  String get planTest => 'Negozio di prova. Niente soldi veri.';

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
  String get planRestore => 'Ripristina acquisti';

  @override
  String get planRestored => 'I tuoi acquisti sono aggiornati';

  @override
  String get planNothing => 'Nessun acquisto per questo account';

  @override
  String get planTerms =>
      'Gli abbonamenti si rinnovano finché non li annulli nel tuo store, almeno un giorno prima del prossimo pagamento. L’acquisto è tuo. La tua metà è inclusa finché siete in coppia.';

  @override
  String get planLifetimeNote => 'Hai già un abbonamento? Comprare Lifetime non lo annulla. Chiudilo nel tuo store.';

  @override
  String get planLifetimeRunning =>
      'Hai un abbonamento attivo. Lifetime non lo annulla, quindi chiudilo anche nel tuo store.';

  @override
  String get planNeedsAccount => 'Prima accedi, così il piano è tuo';

  @override
  String get planTestTitle => 'Acquisto di prova';

  @override
  String planTestBody(String plan) {
    return 'Questo è un server di prova. $plan si attiva senza pagare.';
  }

  @override
  String get planPrivacy => 'Conserviamo un riferimento al tuo acquisto e la data di fine, nessun dato di pagamento.';

  @override
  String get settingsAppearance => 'Aspetto e widget';

  @override
  String get settingsAccessibility =>
      'Dimensione del testo, contrasto e movimento seguono il telefono. I colori di Moly si leggono bene in ogni tema.';

  @override
  String get settingsLicences => 'Licenze';

  @override
  String settingsVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get legalTerms => 'Condizioni d’uso';

  @override
  String get legalPrivacy => 'Informativa sulla privacy';

  @override
  String legalVersion(String date) {
    return 'Versione del $date';
  }

  @override
  String get legalKeep => 'Salva o condividi una copia';

  @override
  String get legalDraft => 'Questa è una bozza. Mancano ancora i dati tra doppie parentesi.';

  @override
  String agreeTerms(int age, String terms) {
    return 'Ho almeno $age anni e accetto le $terms.';
  }

  @override
  String get agreeMissing => 'Spunta la casella per continuare';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get language => 'Lingua';

  @override
  String get legalEnglish => 'Questo testo è solo in inglese.';

  @override
  String get guide => 'Come funziona Moly';

  @override
  String get guideSkip => 'Salta';

  @override
  String get guideNext => 'Avanti';

  @override
  String get guideHow => 'Fammi vedere';

  @override
  String get guideOpen => 'Apri Widget';

  @override
  String get guideShareBody => 'Un tocco mostra alla tua metà come stai.';

  @override
  String get guideLove => 'Manda un po’ d’amore';

  @override
  String get guideLoveBody => 'Un abbraccio, un bacio o solo un ciao.';

  @override
  String get guideHold => 'Tieni premuto';

  @override
  String get guideHoldBody => 'Un punto vuoto della schermata Home.';

  @override
  String get guideEdit => 'Tocca il pennello';

  @override
  String get guideEditBody => 'Su alcuni iPhone c’è scritto Edit.';

  @override
  String get guideMenu => 'Tocca Add Widget';

  @override
  String get guideMenuBody => 'È la prima voce.';

  @override
  String get guideFind => 'Cerca Moly';

  @override
  String get guideFindBody => 'Scrivi il nome, poi toccalo.';

  @override
  String get guideSize => 'Scegli la misura';

  @override
  String get guideSizeBody => 'Scorri, poi tocca Add Widget.';

  @override
  String get guideAdd => '“Aggiungi widget”';

  @override
  String get guideAddBody => 'In Moly, alla pagina Widget.';

  @override
  String get guideAsk => 'Metti sulla Home';

  @override
  String get guideAskBody => 'Il telefono chiede una volta sola. Tutto qui.';

  @override
  String get errorPlan => 'Non è nel tuo piano.';

  @override
  String get togetherFor => 'Insieme da';

  @override
  String get togetherSinceToday => 'Insieme da oggi';

  @override
  String get today => 'oggi';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count giorni', one: '1 giorno');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count anni', one: '1 anno');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days g';
  }

  @override
  String yearsShort(int years) {
    return '$years a';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years a $days g';
  }

  @override
  String get anniversaryAdd => 'Aggiungi anniversario';

  @override
  String get anniversaryChange => 'Cambia la data';

  @override
  String get anniversaryToday => 'Buon anniversario';

  @override
  String get anniversaryTitle => 'Quando vi siete conosciuti?';

  @override
  String anniversarySaved(String name) {
    return 'Salvato per te e $name';
  }

  @override
  String get anniversaryRemoved => 'L’anniversario è stato tolto';

  @override
  String get remove => 'Togli';

  @override
  String get save => 'Salva';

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
  String get errorLimit => 'Un momento può durare al massimo 24 ore.';

  @override
  String get errorEnd => 'Quell’ora è già passata.';

  @override
  String get errorBillingOff => 'Gli acquisti non sono ancora attivi.';

  @override
  String get errorPurchase => 'Non siamo riusciti a confermare l’acquisto. Non è cambiato nulla.';

  @override
  String get widgetDescription =>
      'Il personaggio della tua metà e il momento condiviso. Cambia quando il telefono si aggiorna.';

  @override
  String get widgetOpen => 'Apri Moly';

  @override
  String get hugSent => 'Abbraccio inviato';

  @override
  String get hiSent => 'Ciao inviato';

  @override
  String sharedAt(String time) {
    return 'Condiviso alle $time';
  }

  @override
  String togetherDays(int days) {
    return 'Insieme da $days giorni';
  }

  @override
  String togetherYears(int years) {
    return 'Insieme da $years anni';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return 'Insieme da $years anni e $days giorni';
  }

  @override
  String get agoAfter => ' fa';

  @override
  String get widgetAsChosen => 'Come in Moly';

  @override
  String get widgetLook => 'Aspetto';

  @override
  String get widgetLookBody => 'Scegli design e colori per questo widget.';
}
