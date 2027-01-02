// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class StringsFr extends Strings {
  StringsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'De petits moments d’amour.';

  @override
  String get retry => 'Réessayer';

  @override
  String get cancel => 'Annuler';

  @override
  String get back => 'Retour';

  @override
  String get done => 'Terminé';

  @override
  String get settings => 'Réglages';

  @override
  String get signUpTitle => 'Rejoins Moly';

  @override
  String get signInTitle => 'Te revoilà';

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Nous t’enverrons un code à 6 chiffres.';

  @override
  String get emailHelpMore => 'Pas besoin de mot de passe.';

  @override
  String get clear => 'Effacer';

  @override
  String get emailInvalid => 'Cela ne ressemble pas à une adresse e-mail.';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get codeTitle => 'Regarde tes e-mails';

  @override
  String get codeHelp => 'Saisis le code à 6 chiffres envoyé à';

  @override
  String get codeMissing => 'Pas reçu de code ?';

  @override
  String get codeResend => 'Renvoyer le code';

  @override
  String get codeChangeEmail => 'Changer d’adresse';

  @override
  String get nameTitle => 'Comment t’appelles-tu ?';

  @override
  String get nameHelp => 'Choisis le nom que ta moitié\nverra sur Moly.';

  @override
  String get nameLabel => 'Prénom ou surnom';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Tu pourras le changer plus tard.';

  @override
  String get nameSubmit => 'Créer un compte';

  @override
  String stepOf(int step, int count) {
    return '$step sur $count';
  }

  @override
  String get codeLabel => 'Code de vérification';

  @override
  String get codeSubmit => 'Vérifier l’e-mail';

  @override
  String get codeAgain => 'Envoyer un nouveau code';

  @override
  String get codeResent => 'Un nouveau code est en route';

  @override
  String get characterTitle => 'Ton mini-toi';

  @override
  String get characterHint => 'Voilà comment ta moitié te verra sur son téléphone.';

  @override
  String get nicknameLabel => 'Surnom';

  @override
  String get nicknameMissing => 'Comment ta moitié t’appelle-t-elle ?';

  @override
  String get optionBase => 'Personnage';

  @override
  String get optionSkin => 'Peau';

  @override
  String get optionHairColor => 'Cheveux';

  @override
  String get optionOutfitColor => 'Tenue';

  @override
  String get outfitSets => 'Tenues à motifs';

  @override
  String get outfitSetsBody => 'Assorties aux thèmes. Ta moitié voit ce que tu portes.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number sur $count';
  }

  @override
  String get characterSave => 'C’est tout moi';

  @override
  String get pairTitle => 'Retrouvez-vous';

  @override
  String get pairBody => 'Moly n’est que pour vous deux. Pour se connecter, il faut un oui des deux côtés.';

  @override
  String get pairCreate => 'Créer une invitation';

  @override
  String get pairHaveCode => 'J’ai un code';

  @override
  String get pairCodeLabel => 'Code d’invitation';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Rejoindre';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'La dernière connexion est terminée sur ce téléphone. Garde Moly ouvert jusqu’à avoir du réseau, pour qu’elle se termine des deux côtés.';

  @override
  String get needsPartnerTitle => 'Il te faut d’abord ta moitié';

  @override
  String get inviteTitle => 'Invite ta moitié';

  @override
  String get inviteBody => 'Partage ce code. Il marche une fois, pendant 15 minutes.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Code d’invitation $code';
  }

  @override
  String get inviteShare => 'Partager le code';

  @override
  String inviteShareText(String code) {
    return 'J’ai fait un mini-moi pour ton écran d’accueil. On se connecte sur Moly ? Mon code est $code';
  }

  @override
  String get inviteWaiting => 'En attente de la saisie du code…';

  @override
  String get inviteCancel => 'Annuler l’invitation';

  @override
  String get inviteClosedTitle => 'Cette invitation est fermée';

  @override
  String get inviteClosedBody => 'Elle a été utilisée, annulée ou a expiré. Rien n’a été partagé.';

  @override
  String get inviteFresh => 'Recommencer';

  @override
  String confirmTitle(String name) {
    return 'Se connecter avec $name ?';
  }

  @override
  String get confirmBody =>
      'Vous partagerez vos personnages, vos moments et vos réponses, et l’heure d’envoi. Quiconque regarde un téléphone peut voir son widget.';

  @override
  String get confirmNoLocation => 'Ni position, ni « vu à »';

  @override
  String get confirmAnytime => 'Déconnexion à tout moment';

  @override
  String get confirmYes => 'Confirmer';

  @override
  String get confirmNo => 'Refuser';

  @override
  String confirmWaiting(String name) {
    return 'Tu as dit oui. En attente de $name…';
  }

  @override
  String get you => 'Toi';

  @override
  String get togetherTitle => 'C’est vous deux !';

  @override
  String get togetherBody => 'Ce petit coin de fenêtre est à vous.';

  @override
  String get togetherHello => 'Envoyer un premier coucou';

  @override
  String get statusAwake => 'Debout';

  @override
  String get statusSleeping => 'Au lit';

  @override
  String get statusBusy => 'Pas dispo là';

  @override
  String get statusMissingYou => 'Tu me manques';

  @override
  String get statusFreeForCall => 'Libre pour un appel';

  @override
  String get statusUnknown => 'Partage un moment';

  @override
  String get statusNone => 'Aucun moment partagé';

  @override
  String get sayAwake => 'Debout !';

  @override
  String get saySleeping => 'Bonne nuit';

  @override
  String get sayBusy => 'Pas dispo là';

  @override
  String get sayMissingYou => 'Tu me manques';

  @override
  String get sayFreeForCall => 'On s’appelle ?';

  @override
  String get sayOnMyWay => 'En route !';

  @override
  String get sayTravelling => 'En voyage';

  @override
  String get sayNeedHug => 'Besoin d’un câlin';

  @override
  String get sayLoveYou => 'Je t’aime';

  @override
  String get sayEating => 'Je mange';

  @override
  String get sayNone => 'Aucun moment';

  @override
  String get sayHug => 'Un câlin pour toi !';

  @override
  String get sayHi => 'Coucou !';

  @override
  String get sayKiss => 'Un bisou pour toi !';

  @override
  String get sayMissYouToo => 'Toi aussi !';

  @override
  String get sayFreeNow => 'Je suis libre !';

  @override
  String get gestureMissYouToo => 'Tu me manques aussi';

  @override
  String get gestureHug => 'Câlin';

  @override
  String get gestureHi => 'Coucou';

  @override
  String get gestureKiss => 'Bisou';

  @override
  String get gestureFreeNow => 'Libre';

  @override
  String get gestureBusyNow => 'Pas dispo';

  @override
  String get sendMissYouToo => 'Tu me manques aussi';

  @override
  String get sendHug => 'Faire un câlin';

  @override
  String get sendHi => 'Dire coucou';

  @override
  String get sendKiss => 'Faire un bisou';

  @override
  String get sendFreeNow => 'Je suis libre';

  @override
  String get sendBusyNow => 'Pas dispo là';

  @override
  String receivedMissYouToo(String name) {
    return 'Tu manques aussi à $name';
  }

  @override
  String receivedHi(String name) {
    return '$name te dit coucou';
  }

  @override
  String receivedHug(String name) {
    return '$name te fait un câlin';
  }

  @override
  String receivedKiss(String name) {
    return '$name te fait un bisou';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name est libre';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name n’est pas dispo';
  }

  @override
  String receivedUnknown(String name) {
    return '$name pense à toi';
  }

  @override
  String until(String time) {
    return 'Jusqu’à $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Hors ligne · mis à jour $time';
  }

  @override
  String sendLove(String name) {
    return 'Envoie de l’amour à $name';
  }

  @override
  String fromPartner(String name) {
    return 'De $name';
  }

  @override
  String sentTo(String name) {
    return 'Envoyé à $name';
  }

  @override
  String get editCharacter => 'Modifier mon personnage';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count heures', one: '$count heure');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get pausedBanner => 'Le partage est en pause. Reprends-le dans les Réglages.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Masquer sur ce téléphone';

  @override
  String get settingsPrivacy => 'Partage';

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
  String get settingsPause => 'Mettre en pause';

  @override
  String get settingsPauseBody =>
      'Retire ce que tu partages et arrête les nouveaux moments. Ta moitié ne voit que ton personnage.';

  @override
  String get settingsAccount => 'Compte';

  @override
  String disconnect(String name) {
    return 'Se déconnecter de $name';
  }

  @override
  String disconnectTitle(String name) {
    return 'Se déconnecter de $name ?';
  }

  @override
  String get disconnectBody =>
      'Le partage s’arrête des deux côtés et les moments sont effacés. L’autre téléphone peut montrer la dernière image jusqu’à sa mise à jour. Pour se reconnecter, il faudra un nouveau oui des deux côtés.';

  @override
  String get disconnectYes => 'Se déconnecter';

  @override
  String get logOut => 'Fermer la session';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteTitle => 'Supprimer ton compte ?';

  @override
  String get deleteBody =>
      'La connexion se termine tout de suite des deux côtés et ta session est fermée partout. Après 7 jours, ton adresse e-mail, ton personnage et tout le reste sont effacés.\n\nTu changes d’avis ? Connecte-toi avant et ton compte reste. Il faudra vous reconnecter tous les deux.';

  @override
  String get deleteSendCode => 'M’envoyer un code';

  @override
  String get deleteCodeSent => 'Nous avons envoyé un code à ton adresse e-mail. Saisis-le pour supprimer ton compte.';

  @override
  String get deleteDone => 'Ton compte sera effacé dans 7 jours. Connecte-toi avant pour le garder.';

  @override
  String get deleteCancelled => 'Te revoilà ! Ton compte reste.';

  @override
  String get errorOffline => 'Pas de connexion, on dirait. Réessaie dans un instant.';

  @override
  String get errorNotSent => 'Partage impossible. Rien n’a été envoyé, réessaie.';

  @override
  String get errorCode => 'Ce code est faux ou a expiré.';

  @override
  String get errorTooMany => 'Beaucoup d’essais. Attends quelques minutes.';

  @override
  String get errorSlow => 'C’est plus long que d’habitude, regarde tes e-mails';

  @override
  String get errorMail => 'Impossible d’envoyer l’e-mail. Réessaie bientôt.';

  @override
  String get errorInviteClosed => 'Ce code ne marche plus. Demandes-en un nouveau.';

  @override
  String get errorOwnInvite => 'C’est ton propre code. Envoie-le à ta moitié.';

  @override
  String get errorAlreadyPaired => 'L’un de vous est déjà connecté avec quelqu’un.';

  @override
  String get errorPaused => 'Le partage est en pause. Reprends-le d’abord dans les Réglages.';

  @override
  String get errorMomentPassed => 'Ce moment est déjà passé.';

  @override
  String get errorStatusChanged => 'Ton moment a changé sur un autre téléphone. Regarde et réessaie.';

  @override
  String get errorOther => 'Un problème est survenu. Réessaie.';

  @override
  String get welcomeTitle => 'Un peu plus près,\nmême à distance.';

  @override
  String get welcomeBody => 'Envoie un doux « tu me manques » directement sur l’écran d’accueil de ta moitié.';

  @override
  String get welcomeGuest => 'Continuer sans compte';

  @override
  String get welcomeStart => 'Créer un compte';

  @override
  String get welcomeHaveAccount => 'Déjà un compte ?';

  @override
  String get welcomeSignIn => 'Se connecter';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabWidgets => 'Widgets';

  @override
  String get tabPersonalize => 'Décorer';

  @override
  String previewPartner(String name) {
    return '$name, ta moitié dans cet aperçu';
  }

  @override
  String previewWith(String name) {
    return 'Aperçu avec $name';
  }

  @override
  String get previewNote => 'Rien n’est envoyé.';

  @override
  String get previewNext => 'En voir un autre';

  @override
  String get previewConnect => 'Me connecter avec ma moitié';

  @override
  String get previewOnly => 'Simple aperçu · Rien n’est envoyé';

  @override
  String get previewReset => 'Réinitialiser l’aperçu';

  @override
  String get previewExit => 'Quitter l’aperçu';

  @override
  String get previewSettings => 'Aperçu';

  @override
  String get previewHelp => 'Tu regardes sans compte. Ce que tu essaies reste sur ce téléphone.';

  @override
  String get previewContinue => 'Continuer à regarder';

  @override
  String get needsPartnerBody =>
      'Ici, il faut être deux. Invite ta moitié, et vos moments et câlins passeront d’un téléphone à l’autre.';

  @override
  String get needsAccountTitle => 'On passe au vrai ?';

  @override
  String get needsAccountBody =>
      'Crée un compte ou connecte-toi, puis invite ta moitié. Rien de l’aperçu n’est envoyé.';

  @override
  String get explore => 'Regarder d’abord';

  @override
  String get keepLookTitle => 'Garder le style de l’aperçu ?';

  @override
  String get keepLookBody => 'Tu as choisi des couleurs et une pièce en regardant. Les utiliser aussi pour ce compte ?';

  @override
  String get keepLookYes => 'Les garder';

  @override
  String get keepLookNo => 'Repartir de zéro';

  @override
  String get statusInMeeting => 'En réunion';

  @override
  String get statusStudying => 'En pleine étude';

  @override
  String get statusFocusing => 'Concentration';

  @override
  String get statusOnMyWay => 'En route';

  @override
  String get statusTravelling => 'En voyage';

  @override
  String get statusTakingBreak => 'En pause';

  @override
  String get statusNeedHug => 'Besoin d’un câlin';

  @override
  String get statusThinkingOfYou => 'Je pense à toi';

  @override
  String get statusLoveYou => 'Je t’aime';

  @override
  String get statusEating => 'À table';

  @override
  String get statusWorkingOut => 'En plein sport';

  @override
  String get statusWatching => 'Devant une série';

  @override
  String get statusGaming => 'En pleine partie';

  @override
  String get statusUnwell => 'Pas en forme';

  @override
  String get agoNow => 'À l’instant';

  @override
  String agoSeconds(int count) {
    return 'il y a $count s';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count min',
      one: 'il y a $count min',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'il y a $count h', one: 'il y a $count h');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Hier';

  @override
  String agoSecondsSpoken(int count) {
    return 'il y a $count secondes';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count minutes',
      one: 'il y a $count minute',
    );
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count heures',
      one: 'il y a $count heure',
    );
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'Encore $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'demain $time';
  }

  @override
  String get momentsTitle => 'Moments';

  @override
  String get groupTogether => 'Ensemble';

  @override
  String get groupFocus => 'Concentration';

  @override
  String get groupDaily => 'Chaque jour';

  @override
  String get yourMoment => 'Ton moment';

  @override
  String get shareMoment => 'Partage un moment';

  @override
  String get firstMoment => 'Partage ton premier moment';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get shareMissingYou => 'Tu me manques';

  @override
  String get shareFreeForCall => 'On s’appelle ?';

  @override
  String get shareSleeping => 'Bonne nuit';

  @override
  String get shareWatching => 'Série';

  @override
  String get shareUnwell => 'Malade';

  @override
  String get nothingYet => 'Aucun moment';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String get howLong => 'Pour combien de temps ?';

  @override
  String get untilWhen => 'Jusqu’à quand ?';

  @override
  String get custom => 'Autre';

  @override
  String get customMinutes => 'Minutes, de 5 à 1440';

  @override
  String visibleTo(String time, String name) {
    return 'Jusqu’à $time · visible pour $name';
  }

  @override
  String get share => 'Partager';

  @override
  String addMinutes(int count) {
    return '+$count min';
  }

  @override
  String get changeEnd => 'Changer l’heure de fin';

  @override
  String get endNow => 'Terminer maintenant';

  @override
  String replaceTitle(String moment) {
    return 'Remplacer « $moment » ?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Un seul moment à la fois. $name verra « $next » à la place.';
  }

  @override
  String get replaceYes => 'Remplacer';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Moment terminé';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Maintenant jusqu’à $time';
  }

  @override
  String get widgetsTitle => 'Widgets';

  @override
  String widgetsBody(String name) {
    return '$name sur ton écran d’accueil. L’image change quand ton téléphone se met à jour, ce qui peut prendre du temps.';
  }

  @override
  String get widgetAdd => 'Ajouter le widget';

  @override
  String get widgetCustomize => 'Décorer le widget';

  @override
  String get widgetLater => 'Plus tard';

  @override
  String get widgetSmall => 'Petit';

  @override
  String get widgetWide => 'Large';

  @override
  String get widgetSize => 'Taille';

  @override
  String get widgetColor => 'Couleur';

  @override
  String get widgetSignature => 'Original';

  @override
  String get widgetMatchApp => 'Comme l’app';

  @override
  String get widgetMatchMoment => 'Comme le moment';

  @override
  String get widgetOnHome => 'Sur ton écran d’accueil';

  @override
  String get widgetNew => 'Nouveau widget';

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
  String get widgetApplied => 'Enregistré. Ton widget se redessine.';

  @override
  String get widgetAsked => 'Ton téléphone demande s’il faut l’ajouter.';

  @override
  String get widgetPlaced => 'Il est sur ton écran d’accueil';

  @override
  String get widgetManual =>
      '1. Appuie longuement sur un espace vide de l’écran d’accueil.\n2. Touche Widgets et cherche Moly.\n3. Fais glisser un widget où tu veux.\nPuis choisis son design ici.';

  @override
  String get widgetManualIos =>
      'Tes widgets portent le style choisi ici. Pour n’en changer qu’un, appuie dessus longuement et touche Edit Widget.';

  @override
  String get widgetManualTitle => 'Ajoute-le toi-même';

  @override
  String get widgetName => 'Afficher le surnom';

  @override
  String get widgetDays => 'Afficher l’anniversaire';

  @override
  String get widgetDaysBody => 'Sur le widget large';

  @override
  String get widgetCalm => 'Moins de décor';

  @override
  String get widgetHideBody =>
      'Chaque widget Moly montre un cœur à la place de ta moitié. Tu continues à partager comme d’habitude.';

  @override
  String widgetHint(String name) {
    return 'Vois $name sans ouvrir Moly.';
  }

  @override
  String get designPinkHeart => 'Cœur rose';

  @override
  String get designMoonlight => 'Clair de lune';

  @override
  String get designBloom => 'En fleur';

  @override
  String get designPostcard => 'Carte postale';

  @override
  String get designSimple => 'Simple';

  @override
  String get designWindowSeat => 'Près de la fenêtre';

  @override
  String get designLoveLetter => 'Lettre d’amour';

  @override
  String get designStorybook => 'Livre de contes';

  @override
  String get designHeartLocket => 'Médaillon';

  @override
  String get designNightGarden => 'Jardin de nuit';

  @override
  String get personalizeTitle => 'Fais-en ton Moly';

  @override
  String get personalizeBody => 'Seul ce téléphone change. Ta moitié garde son style.';

  @override
  String get personalizeHint => 'Couleurs, pièces et cartes postales, juste pour ce téléphone.';

  @override
  String get personalizeOpen => 'Décorer';

  @override
  String get previewHome => 'Accueil';

  @override
  String get previewPostcard => 'Carte postale';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Thèmes';

  @override
  String get themeBlush => 'Blush';

  @override
  String get themeLavender => 'Lavande';

  @override
  String get themeSage => 'Sauge';

  @override
  String get themeMidnight => 'Minuit';

  @override
  String get themePicnic => 'Pique-nique pêche';

  @override
  String get themeCafe => 'Café et pluie';

  @override
  String get themeRose => 'Roseraie';

  @override
  String get themeStarglow => 'Lueur d’étoiles';

  @override
  String get themeCherry => 'Fleur de cerisier';

  @override
  String get themeOcean => 'Brise marine';

  @override
  String get themeAutumn => 'Lettres d’automne';

  @override
  String get themeWinter => 'Lueur d’hiver';

  @override
  String get frames => 'Cartes postales';

  @override
  String get framePaper => 'Papier';

  @override
  String get frameHeart => 'Cœurs';

  @override
  String get framePearl => 'Perles';

  @override
  String get frameRibbon => 'Ruban';

  @override
  String get brightness => 'Clair et sombre';

  @override
  String get brightnessSystem => 'Comme mon téléphone';

  @override
  String get brightnessLight => 'Clair';

  @override
  String get brightnessDark => 'Sombre';

  @override
  String get rooms => 'Fonds';

  @override
  String get roomTheme => 'Pièce du thème';

  @override
  String get roomDay => 'Pièce au clair de lune le soir';

  @override
  String get roomDayBody => 'De 19 h à 6 h, selon l’horloge de ce téléphone.';

  @override
  String get accent => 'Couleur perso';

  @override
  String get accentNone => 'Couleur du thème';

  @override
  String get accentUnfit => 'Cette couleur serait dure à lire ici. Essaie plus foncé ou plus clair.';

  @override
  String get characters => 'Personnages';

  @override
  String get charactersBody => 'Ton mini-toi. Ta moitié le voit.';

  @override
  String get shortcuts => 'Raccourcis';

  @override
  String get shortcutsBody => 'Ils viennent en premier sur l’Accueil. Glisse pour trier, balaie à gauche pour retirer.';

  @override
  String get shortcutAdd => 'Ajouter un raccourci';

  @override
  String get shortcutChange => 'Changer les raccourcis';

  @override
  String get shortcutRemove => 'Retirer';

  @override
  String get shortcutPick => 'Choisis tes favoris';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count places sur $most à l’Accueil';
  }

  @override
  String get ownTitle => 'Les tiens';

  @override
  String get ownNew => 'Nouveau';

  @override
  String get ownPage => 'Ton propre moment';

  @override
  String get ownPictures => 'Dessins';

  @override
  String get ownEmoji => 'Emojis';

  @override
  String get ownAnyEmoji => 'Un autre emoji';

  @override
  String get ownHint => 'En cuisine';

  @override
  String get ownMade => 'Épingle-le à l’Accueil ou change l’ordre.';

  @override
  String get ownDeleteBody => 'Il disparaît aussi de ton Accueil.';

  @override
  String get ownEdit => 'Modifier le moment';

  @override
  String get usualLength => 'Durée habituelle';

  @override
  String get favoriteReply => 'Réponse favorite';

  @override
  String get favoriteReplyNone => 'Celle qui convient';

  @override
  String get presets => 'Mes styles';

  @override
  String presetsBody(int count, int limit) {
    return '$count sur $limit enregistrés';
  }

  @override
  String get presetSave => 'Enregistrer ce style';

  @override
  String get presetName => 'Nom';

  @override
  String get presetRename => 'Renommer';

  @override
  String get presetDelete => 'Supprimer';

  @override
  String presetOptions(String name) {
    return 'Options de $name';
  }

  @override
  String presetLimit(int limit) {
    return 'Tu en as $limit. Une formule plus grande a de la place pour d’autres.';
  }

  @override
  String get presetReadOnly => 'Gardé de ton ancienne formule. Tu peux l’utiliser ou le supprimer.';

  @override
  String get presetDeleteBody => 'Seul ce style enregistré disparaît. Moly reste comme il est.';

  @override
  String presetDeleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get schedule => 'Horaires';

  @override
  String scheduleBody(int count) {
    return 'Passe à un style enregistré à une heure donnée. Jusqu’à $count.';
  }

  @override
  String get scheduleActive =>
      'Tes horaires choisissent le style en ce moment. Ce que tu appliques ici se verra quand les horaires seront vides.';

  @override
  String get scheduleAdd => 'Ajouter une heure';

  @override
  String get scheduleNeedsPreset => 'Enregistre d’abord un style';

  @override
  String get apply => 'Appliquer';

  @override
  String get applied => 'Enregistré sur ce téléphone';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get resetTitle => 'Réinitialiser le style de Moly ?';

  @override
  String get resetBody =>
      'Couleurs, pièce, carte postale et raccourcis reviennent au début. Tes styles enregistrés restent.';

  @override
  String includedIn(String plan) {
    return 'Inclus dans $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'Ce style utilise un élément de $plan. Tu peux continuer à le regarder ici.';
  }

  @override
  String get seePlans => 'Voir les formules';

  @override
  String get plans => 'Formules';

  @override
  String get plansTitle => 'Choisissez ce qui vous va';

  @override
  String get plansBody =>
      'Tout ce qui vous relie est gratuit, pour vous deux. Les formules ajoutent seulement des façons de décorer.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Rien à payer';

  @override
  String get planFreeBody =>
      'Tous les moments, minuteurs, réponses, connexion et confidentialité. Les deux widgets illustrés.';

  @override
  String get planMonthly => 'Par mois';

  @override
  String get planYearly => 'Par an';

  @override
  String planInstead(String price, String before) {
    return '$price, au lieu de $before pour douze mois séparés';
  }

  @override
  String planSave(int percent) {
    return '$percent % d’économie';
  }

  @override
  String get planOnce => 'Un paiement, pour toujours';

  @override
  String planOncePrice(String price) {
    return '$price une fois';
  }

  @override
  String planPerMonth(String price) {
    return '$price par mois';
  }

  @override
  String planPerYear(String price) {
    return '$price par an';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets designs de widget, $themes thèmes, $rooms pièces';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits tenues assorties, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(
      presets,
      locale: localeName,
      other: '$presets styles enregistrés',
      one: '$presets style enregistré',
    );
    return '$frames cartes postales, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Couleur perso et des horaires pour tes styles';

  @override
  String get planLifetime => 'Tout Pro, pour toujours';

  @override
  String get planCovers => 'Pour vous deux';

  @override
  String planAll(String plan) {
    return 'Tout ce qu’il y a dans $plan';
  }

  @override
  String planMoreThemes(int count) {
    return '$count thèmes de plus, chacun avec sa pièce';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames cartes postales de plus et $outfits tenues à motifs';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count designs de widget de plus';
  }

  @override
  String planMorePresets(int count) {
    return 'Jusqu’à $count styles enregistrés';
  }

  @override
  String get planNoSubscription => 'Un seul paiement, sans abonnement';

  @override
  String get planWidgets => 'Designs de widget';

  @override
  String get planCompare => 'Côte à côte';

  @override
  String get planCompareNote => 'Lifetime contient tout ce que contient Pro.';

  @override
  String get planRowMonth => 'Prix par mois';

  @override
  String get planRowYear => 'Prix par an';

  @override
  String get planRowMoments => 'Moments, réponses et connexion';

  @override
  String get planRowWidgets => 'Designs de widget';

  @override
  String get planRowThemes => 'Thèmes et pièces';

  @override
  String get planRowFrames => 'Cartes postales';

  @override
  String get planRowPresets => 'Styles enregistrés';

  @override
  String get planHas => 'oui';

  @override
  String get planHasNot => 'non';

  @override
  String get planOffShort => 'Pas encore en vente. Les prix peuvent changer.';

  @override
  String get planOpenPersonalize => 'Essaie-le dans Décorer';

  @override
  String get planCurrent => 'Ta formule';

  @override
  String get planThroughPartner => 'Incluse grâce à ta moitié';

  @override
  String get planPending => 'Ton achat attend la réponse du store.';

  @override
  String get planGrace => 'Le store n’a pas pu renouveler. Ta formule continue pendant qu’il réessaie.';

  @override
  String planCanceled(String date) {
    return 'Ne sera pas renouvelée. À toi jusqu’au $date.';
  }

  @override
  String planUntil(String date) {
    return 'Renouvelée le $date.';
  }

  @override
  String get planEnded => 'Ta formule est terminée. Tes choix sont gardés et reviennent si tu renouvelles.';

  @override
  String planBuy(String plan) {
    return 'Prendre $plan';
  }

  @override
  String get planKeepFree => 'Rester sur Free';

  @override
  String get planOff => 'Pas encore en vente. Tu peux déjà essayer chaque style dans Décorer.';

  @override
  String get planTest => 'Boutique de test. Pas d’argent réel.';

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
  String get planRestore => 'Restaurer les achats';

  @override
  String get planRestored => 'Tes achats sont à jour';

  @override
  String get planNothing => 'Aucun achat pour ce compte';

  @override
  String get planTerms =>
      'Les abonnements se renouvellent jusqu’à leur annulation dans ton store, au moins un jour avant le prochain paiement. L’achat t’appartient. Ta moitié est incluse tant que vous êtes connectés.';

  @override
  String get planLifetimeNote => 'Déjà un abonnement ? Acheter Lifetime ne l’annule pas. Arrête-le dans ton store.';

  @override
  String get planLifetimeRunning =>
      'Tu as un abonnement en cours. Lifetime ne l’annule pas, arrête-le aussi dans ton store.';

  @override
  String get planNeedsAccount => 'Connecte-toi d’abord, pour que la formule soit à toi';

  @override
  String get planTestTitle => 'Achat de test';

  @override
  String planTestBody(String plan) {
    return 'Ceci est un serveur de test. $plan s’active sans payer.';
  }

  @override
  String get planPrivacy => 'Nous gardons une référence de ton achat et sa date de fin, aucune donnée de paiement.';

  @override
  String get settingsAppearance => 'Style et widgets';

  @override
  String get settingsAccessibility =>
      'Taille du texte, contraste et animations suivent les réglages de ton téléphone. Les couleurs de Moly restent lisibles dans chaque thème.';

  @override
  String get settingsLicences => 'Licences';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get legalTerms => 'Conditions d’utilisation';

  @override
  String get legalPrivacy => 'Politique de confidentialité';

  @override
  String legalVersion(String date) {
    return 'Version du $date';
  }

  @override
  String get legalKeep => 'Garder ou partager une copie';

  @override
  String get legalDraft => 'Ceci est un brouillon. Les détails entre doubles crochets manquent encore.';

  @override
  String agreeTerms(int age, String terms) {
    return 'J’ai au moins $age ans et j’accepte les $terms.';
  }

  @override
  String get agreeMissing => 'Coche la case pour continuer';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get language => 'Langue';

  @override
  String get legalEnglish => 'Ce texte n’existe qu’en anglais.';

  @override
  String get guide => 'Comment marche Moly';

  @override
  String get guideSkip => 'Passer';

  @override
  String get guideNext => 'Suivant';

  @override
  String get guideHow => 'Montre-moi';

  @override
  String get guideOpen => 'Ouvrir Widgets';

  @override
  String get guideShareBody => 'Un geste montre à ta moitié comment tu vas.';

  @override
  String get guideLove => 'Envoie un peu d’amour';

  @override
  String get guideLoveBody => 'Un câlin, un bisou ou juste un coucou.';

  @override
  String get guideHold => 'Appuie longuement';

  @override
  String get guideHoldBody => 'Sur un espace vide de l’écran d’accueil.';

  @override
  String get guideEdit => 'Touche le pinceau';

  @override
  String get guideEditBody => 'Sur certains iPhone, il est écrit Edit.';

  @override
  String get guideMenu => 'Touche Add Widget';

  @override
  String get guideMenuBody => 'C’est le premier choix.';

  @override
  String get guideFind => 'Cherche Moly';

  @override
  String get guideFindBody => 'Tape son nom, puis touche-le.';

  @override
  String get guideSize => 'Choisis une taille';

  @override
  String get guideSizeBody => 'Balaie, puis touche Add Widget.';

  @override
  String get guideAdd => '« Ajouter le widget »';

  @override
  String get guideAddBody => 'Dans Moly, à la page Widgets.';

  @override
  String get guideAsk => 'Ajoute-le à l’accueil';

  @override
  String get guideAskBody => 'Ton téléphone demande une fois. C’est tout.';

  @override
  String get errorPlan => 'Ce n’est pas dans ta formule.';

  @override
  String get togetherFor => 'Ensemble depuis';

  @override
  String get togetherSinceToday => 'Ensemble depuis aujourd’hui';

  @override
  String get today => 'aujourd’hui';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count jours', one: '$count jour');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ans', one: '$count an');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days j';
  }

  @override
  String yearsShort(int years) {
    return '$years a';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years a $days j';
  }

  @override
  String get anniversaryAdd => 'Ajouter l’anniversaire';

  @override
  String get anniversaryChange => 'Changer la date';

  @override
  String get anniversaryToday => 'Joyeux anniversaire à vous';

  @override
  String get anniversaryTitle => 'Quand vous êtes-vous rencontrés ?';

  @override
  String anniversarySaved(String name) {
    return 'Enregistré pour toi et $name';
  }

  @override
  String get anniversaryRemoved => 'L’anniversaire est retiré';

  @override
  String get remove => 'Retirer';

  @override
  String get save => 'Enregistrer';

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
  String get errorLimit => 'Un moment peut durer 24 heures au plus.';

  @override
  String get errorEnd => 'Cette heure est déjà passée.';

  @override
  String get errorBillingOff => 'Les achats ne sont pas encore activés.';

  @override
  String get errorPurchase => 'Impossible de confirmer cet achat. Rien n’a changé.';

  @override
  String get widgetDescription =>
      'Le personnage de ta moitié et le moment partagé. Change quand ton téléphone se met à jour.';

  @override
  String get widgetOpen => 'Ouvrir Moly';

  @override
  String get hugSent => 'Câlin envoyé';

  @override
  String get hiSent => 'Coucou envoyé';

  @override
  String sharedAt(String time) {
    return 'Partagé à $time';
  }

  @override
  String togetherDays(int days) {
    return '$days jours ensemble';
  }

  @override
  String togetherYears(int years) {
    return '$years ans ensemble';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '$years ans et $days jours ensemble';
  }

  @override
  String get agoAfter => '';

  @override
  String get widgetAsChosen => 'Comme dans Moly';

  @override
  String get widgetLook => 'Style';

  @override
  String get widgetLookBody => 'Choisis un design et des couleurs pour ce widget.';
}
