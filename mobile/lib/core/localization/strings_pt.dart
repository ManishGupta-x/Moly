// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class StringsPt extends Strings {
  StringsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Pequenos momentos de amor.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Voltar';

  @override
  String get done => 'Pronto';

  @override
  String get settings => 'Ajustes';

  @override
  String get signUpTitle => 'Entre no Moly';

  @override
  String get signInTitle => 'Que bom ver você';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Vamos enviar um código de 6 dígitos.';

  @override
  String get emailHelpMore => 'Não precisa de senha.';

  @override
  String get clear => 'Limpar';

  @override
  String get emailInvalid => 'Isso não parece um e-mail.';

  @override
  String get sendCode => 'Enviar código';

  @override
  String get codeTitle => 'Veja seu e-mail';

  @override
  String get codeHelp => 'Digite o código de 6 dígitos que enviamos para';

  @override
  String get codeMissing => 'Não recebeu o código?';

  @override
  String get codeResend => 'Reenviar código';

  @override
  String get codeChangeEmail => 'Trocar e-mail';

  @override
  String get nameTitle => 'Qual é o seu nome?';

  @override
  String get nameHelp => 'Escolha o nome que seu amor\nvai ver no Moly.';

  @override
  String get nameLabel => 'Nome ou apelido';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Dá para mudar depois.';

  @override
  String get nameSubmit => 'Criar conta';

  @override
  String stepOf(int step, int count) {
    return '$step de $count';
  }

  @override
  String get codeLabel => 'Código de verificação';

  @override
  String get codeSubmit => 'Verificar e-mail';

  @override
  String get codeAgain => 'Enviar outro código';

  @override
  String get codeResent => 'Um novo código está a caminho';

  @override
  String get characterTitle => 'Seu mini você';

  @override
  String get characterHint => 'É assim que você aparece no outro celular.';

  @override
  String get nicknameLabel => 'Apelido';

  @override
  String get nicknameMissing => 'Como seu amor chama você?';

  @override
  String get optionBase => 'Personagem';

  @override
  String get optionSkin => 'Pele';

  @override
  String get optionHairColor => 'Cabelo';

  @override
  String get optionOutfitColor => 'Roupa';

  @override
  String get outfitSets => 'Roupas estampadas';

  @override
  String get outfitSetsBody => 'Combinam com os temas. Seu amor vê o que você veste.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number de $count';
  }

  @override
  String get characterSave => 'Esta é a minha cara';

  @override
  String get pairTitle => 'Encontrem um ao outro';

  @override
  String get pairBody => 'O Moly é só para vocês dois. Para conectar, os dois lados dizem sim.';

  @override
  String get pairCreate => 'Criar convite';

  @override
  String get pairHaveCode => 'Tenho um código';

  @override
  String get pairCodeLabel => 'Código do convite';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Entrar';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'A última conexão terminou neste celular. Deixe o Moly aberto até ter internet, para terminar nos dois lados.';

  @override
  String get needsPartnerTitle => 'Primeiro falta o seu amor';

  @override
  String get inviteTitle => 'Convide seu amor';

  @override
  String get inviteBody => 'Envie este código. Vale uma vez, por 15 minutos.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Código do convite $code';
  }

  @override
  String get inviteShare => 'Enviar o código';

  @override
  String inviteShareText(String code) {
    return 'Fiz um mini eu para a sua tela de início. Vamos conectar no Moly? Meu código é $code';
  }

  @override
  String get inviteWaiting => 'Esperando o código ser digitado…';

  @override
  String get inviteCancel => 'Cancelar convite';

  @override
  String get inviteClosedTitle => 'Este convite foi encerrado';

  @override
  String get inviteClosedBody => 'Foi usado, cancelado ou expirou. Nada foi compartilhado.';

  @override
  String get inviteFresh => 'Começar de novo';

  @override
  String confirmTitle(String name) {
    return 'Conectar com $name?';
  }

  @override
  String get confirmBody =>
      'Vocês vão compartilhar personagens, momentos e respostas, e quando foram enviados. Quem olhar um celular pode ver o widget.';

  @override
  String get confirmNoLocation => 'Sem localização, sem “visto por último”';

  @override
  String get confirmAnytime => 'Desconecte quando quiser';

  @override
  String get confirmYes => 'Confirmar';

  @override
  String get confirmNo => 'Recusar';

  @override
  String confirmWaiting(String name) {
    return 'Você disse sim. Esperando $name…';
  }

  @override
  String get you => 'Você';

  @override
  String get togetherTitle => 'Agora são vocês dois!';

  @override
  String get togetherBody => 'Este cantinho na janela agora é de vocês.';

  @override
  String get togetherHello => 'Enviar o primeiro oi';

  @override
  String get statusAwake => 'De pé';

  @override
  String get statusSleeping => 'Dormindo';

  @override
  String get statusBusy => 'Agora não posso';

  @override
  String get statusMissingYou => 'Com saudade';

  @override
  String get statusFreeForCall => 'Livre para ligar';

  @override
  String get statusUnknown => 'Um momento';

  @override
  String get statusNone => 'Nada compartilhado';

  @override
  String get sayAwake => 'Já de pé!';

  @override
  String get saySleeping => 'Boa noite';

  @override
  String get sayBusy => 'Agora não posso';

  @override
  String get sayMissingYou => 'Saudade de você';

  @override
  String get sayFreeForCall => 'Posso ligar?';

  @override
  String get sayOnMyWay => 'Estou a caminho!';

  @override
  String get sayTravelling => 'Estou viajando';

  @override
  String get sayNeedHug => 'Quero um abraço';

  @override
  String get sayLoveYou => 'Amo você';

  @override
  String get sayEating => 'Estou comendo';

  @override
  String get sayNone => 'Nenhum momento';

  @override
  String get sayHug => 'Abraço para você!';

  @override
  String get sayHi => 'Oi!';

  @override
  String get sayKiss => 'Um beijo para você!';

  @override
  String get sayMissYouToo => 'Também com saudade!';

  @override
  String get sayFreeNow => 'Agora posso falar!';

  @override
  String get gestureMissYouToo => 'Também com saudade';

  @override
  String get gestureHug => 'Abraço';

  @override
  String get gestureHi => 'Oi';

  @override
  String get gestureKiss => 'Beijo';

  @override
  String get gestureFreeNow => 'Agora posso';

  @override
  String get gestureBusyNow => 'Agora não';

  @override
  String get sendMissYouToo => 'Também com saudade';

  @override
  String get sendHug => 'Mandar abraço';

  @override
  String get sendHi => 'Dizer oi';

  @override
  String get sendKiss => 'Mandar beijo';

  @override
  String get sendFreeNow => 'Agora posso falar';

  @override
  String get sendBusyNow => 'Agora não posso';

  @override
  String receivedMissYouToo(String name) {
    return '$name também está com saudade';
  }

  @override
  String receivedHi(String name) {
    return '$name mandou um oi';
  }

  @override
  String receivedHug(String name) {
    return '$name mandou um abraço';
  }

  @override
  String receivedKiss(String name) {
    return '$name mandou um beijo';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name agora pode falar';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name agora não pode';
  }

  @override
  String receivedUnknown(String name) {
    return '$name está pensando em você';
  }

  @override
  String until(String time) {
    return 'Até $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Sem internet · atualizado $time';
  }

  @override
  String sendLove(String name) {
    return 'Mande amor para $name';
  }

  @override
  String fromPartner(String name) {
    return 'De $name';
  }

  @override
  String sentTo(String name) {
    return 'Enviado para $name';
  }

  @override
  String get editCharacter => 'Editar meu personagem';

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count horas', one: '1 hora');
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get pausedBanner => 'O compartilhamento está em pausa. Reative nos Ajustes.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Ocultar neste celular';

  @override
  String get settingsPrivacy => 'Compartilhamento';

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
  String get settingsPause => 'Pausar';

  @override
  String get settingsPauseBody =>
      'Retira o que você compartilha agora e para os novos momentos. Seu amor vê só o seu personagem.';

  @override
  String get settingsAccount => 'Conta';

  @override
  String disconnect(String name) {
    return 'Desconectar de $name';
  }

  @override
  String disconnectTitle(String name) {
    return 'Desconectar de $name?';
  }

  @override
  String get disconnectBody =>
      'O compartilhamento para nos dois lados e os momentos são apagados. O outro celular pode mostrar a última imagem até atualizar. Para conectar de novo, os dois lados precisam dizer sim.';

  @override
  String get disconnectYes => 'Desconectar';

  @override
  String get logOut => 'Sair';

  @override
  String get deleteAccount => 'Excluir minha conta';

  @override
  String get deleteTitle => 'Excluir sua conta?';

  @override
  String get deleteBody =>
      'A conexão termina na hora para os dois lados e você sai em todos os aparelhos. Depois de 7 dias, seu e-mail, seu personagem e todo o resto são apagados.\n\nMudou de ideia? Entre antes disso e sua conta fica. Vocês teriam que conectar de novo.';

  @override
  String get deleteSendCode => 'Enviar um código';

  @override
  String get deleteCodeSent => 'Enviamos um código para o seu e-mail. Digite-o para excluir a conta.';

  @override
  String get deleteDone => 'Sua conta será apagada em 7 dias. Entre antes para mantê-la.';

  @override
  String get deleteCancelled => 'Que bom ver você! Sua conta fica.';

  @override
  String get errorOffline => 'Parece que você está sem internet. Tente daqui a pouco.';

  @override
  String get errorNotSent => 'Não deu para compartilhar. Nada foi enviado, tente de novo.';

  @override
  String get errorCode => 'O código está errado ou expirou.';

  @override
  String get errorTooMany => 'Foram muitas tentativas. Espere alguns minutos.';

  @override
  String get errorSlow => 'Está demorando mais que o normal, veja seu e-mail';

  @override
  String get errorMail => 'Não conseguimos enviar o e-mail. Tente daqui a pouco.';

  @override
  String get errorInviteClosed => 'Esse código não funciona mais. Peça um novo.';

  @override
  String get errorOwnInvite => 'Esse é o seu próprio código. Envie para o seu amor.';

  @override
  String get errorAlreadyPaired => 'Um de vocês já está conectado com alguém.';

  @override
  String get errorPaused => 'O compartilhamento está em pausa. Reative primeiro nos Ajustes.';

  @override
  String get errorMomentPassed => 'Esse momento já passou.';

  @override
  String get errorStatusChanged => 'Seu momento mudou em outro celular. Dê uma olhada e tente de novo.';

  @override
  String get errorOther => 'Algo deu errado. Tente de novo.';

  @override
  String get welcomeTitle => 'Um pouco mais perto,\nmesmo longe.';

  @override
  String get welcomeBody => 'Mande um “saudade de você” direto para a tela de início do seu amor.';

  @override
  String get welcomeGuest => 'Entrar como visitante';

  @override
  String get welcomeStart => 'Criar conta';

  @override
  String get welcomeHaveAccount => 'Já tem conta?';

  @override
  String get welcomeSignIn => 'Entrar';

  @override
  String get tabHome => 'Início';

  @override
  String get tabWidgets => 'Widgets';

  @override
  String get tabPersonalize => 'Personalizar';

  @override
  String previewPartner(String name) {
    return '$name, seu amor neste teste';
  }

  @override
  String previewWith(String name) {
    return 'Teste com $name';
  }

  @override
  String get previewNote => 'Nada é enviado.';

  @override
  String get previewNext => 'Ver outro';

  @override
  String get previewConnect => 'Conectar com meu amor';

  @override
  String get previewOnly => 'Só um teste · Nada foi enviado';

  @override
  String get previewReset => 'Reiniciar teste';

  @override
  String get previewExit => 'Sair do teste';

  @override
  String get previewSettings => 'Teste';

  @override
  String get previewHelp => 'Você está olhando sem conta. O que testar fica neste celular.';

  @override
  String get previewContinue => 'Continuar olhando';

  @override
  String get needsPartnerBody =>
      'Esta parte precisa de vocês dois. Convide seu amor, e os momentos e abraços chegam de um celular ao outro.';

  @override
  String get needsAccountTitle => 'Vamos para valer?';

  @override
  String get needsAccountBody => 'Crie uma conta ou entre, depois convide seu amor. Nada do teste é enviado.';

  @override
  String get explore => 'Olhar primeiro';

  @override
  String get keepLookTitle => 'Manter o visual do teste?';

  @override
  String get keepLookBody => 'Você escolheu cores e um quarto enquanto olhava. Usar também nesta conta?';

  @override
  String get keepLookYes => 'Manter';

  @override
  String get keepLookNo => 'Começar do zero';

  @override
  String get statusInMeeting => 'Em reunião';

  @override
  String get statusStudying => 'Estudando';

  @override
  String get statusFocusing => 'Foco total';

  @override
  String get statusOnMyWay => 'A caminho';

  @override
  String get statusTravelling => 'Viajando';

  @override
  String get statusTakingBreak => 'Fazendo uma pausa';

  @override
  String get statusNeedHug => 'Quero um abraço';

  @override
  String get statusThinkingOfYou => 'Pensando em você';

  @override
  String get statusLoveYou => 'Amo você';

  @override
  String get statusEating => 'Comendo';

  @override
  String get statusWorkingOut => 'Treinando';

  @override
  String get statusWatching => 'Vendo uma série';

  @override
  String get statusGaming => 'Jogando';

  @override
  String get statusUnwell => 'Não estou bem';

  @override
  String get agoNow => 'Agora mesmo';

  @override
  String agoSeconds(int count) {
    return 'há $count s';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'há $count min', one: 'há 1 min');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'há $count h', one: 'há 1 h');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Ontem';

  @override
  String agoSecondsSpoken(int count) {
    return 'há $count segundos';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'há $count minutos', one: 'há 1 minuto');
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'há $count horas', one: 'há 1 hora');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'Faltam $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'amanhã $time';
  }

  @override
  String get momentsTitle => 'Momentos';

  @override
  String get groupTogether => 'Juntos';

  @override
  String get groupFocus => 'Foco';

  @override
  String get groupDaily => 'Todo dia';

  @override
  String get yourMoment => 'Seu momento';

  @override
  String get shareMoment => 'Compartilhe um momento';

  @override
  String get firstMoment => 'Compartilhe seu primeiro momento';

  @override
  String get seeAll => 'Ver tudo';

  @override
  String get shareMissingYou => 'Saudade';

  @override
  String get shareFreeForCall => 'Posso ligar?';

  @override
  String get shareSleeping => 'Boa noite';

  @override
  String get shareWatching => 'Uma série';

  @override
  String get shareUnwell => 'Mal-estar';

  @override
  String get nothingYet => 'Nenhum momento';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String get howLong => 'Por quanto tempo?';

  @override
  String get untilWhen => 'Até quando?';

  @override
  String get custom => 'Outro';

  @override
  String get customMinutes => 'Minutos, de 5 a 1440';

  @override
  String visibleTo(String time, String name) {
    return 'Até $time · visível para $name';
  }

  @override
  String get share => 'Compartilhar';

  @override
  String addMinutes(int count) {
    return '+$count min';
  }

  @override
  String get changeEnd => 'Mudar o fim';

  @override
  String get endNow => 'Encerrar agora';

  @override
  String replaceTitle(String moment) {
    return 'Trocar “$moment”?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Dá para compartilhar um momento por vez. $name vai ver “$next” no lugar.';
  }

  @override
  String get replaceYes => 'Trocar';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Momento encerrado';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Agora até $time';
  }

  @override
  String get widgetsTitle => 'Widgets';

  @override
  String widgetsBody(String name) {
    return '$name na sua tela de início. A imagem muda quando o celular atualiza, e isso pode demorar.';
  }

  @override
  String get widgetAdd => 'Adicionar widget';

  @override
  String get widgetCustomize => 'Personalizar widget';

  @override
  String get widgetLater => 'Talvez depois';

  @override
  String get widgetSmall => 'Pequeno';

  @override
  String get widgetWide => 'Largo';

  @override
  String get widgetSize => 'Tamanho';

  @override
  String get widgetColor => 'Cor';

  @override
  String get widgetSignature => 'Original';

  @override
  String get widgetMatchApp => 'Como o app';

  @override
  String get widgetMatchMoment => 'Como o momento';

  @override
  String get widgetOnHome => 'Na sua tela de início';

  @override
  String get widgetNew => 'Novo widget';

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
  String get widgetApplied => 'Salvo. Seu widget está sendo redesenhado.';

  @override
  String get widgetAsked => 'Seu celular está perguntando se quer adicionar.';

  @override
  String get widgetPlaced => 'Está na sua tela de início';

  @override
  String get widgetManual =>
      '1. Toque e segure um espaço vazio da tela de início.\n2. Toque em Widgets e procure Moly.\n3. Arraste um widget para onde quiser.\nDepois escolha o design aqui.';

  @override
  String get widgetManualIos =>
      'Seus widgets usam o visual escolhido aqui. Para mudar só um, toque e segure nele e toque em Edit Widget.';

  @override
  String get widgetManualTitle => 'Adicione você';

  @override
  String get widgetName => 'Mostrar apelido';

  @override
  String get widgetDays => 'Mostrar aniversário';

  @override
  String get widgetDaysBody => 'No widget largo';

  @override
  String get widgetCalm => 'Menos decoração';

  @override
  String get widgetHideBody =>
      'Todo widget do Moly mostra um coração no lugar do seu amor. Você continua compartilhando normalmente.';

  @override
  String widgetHint(String name) {
    return 'Veja $name sem abrir o Moly.';
  }

  @override
  String get designPinkHeart => 'Coração rosa';

  @override
  String get designMoonlight => 'Luar';

  @override
  String get designBloom => 'Florescer';

  @override
  String get designPostcard => 'Postal';

  @override
  String get designSimple => 'Simples';

  @override
  String get designWindowSeat => 'Na janela';

  @override
  String get designLoveLetter => 'Carta de amor';

  @override
  String get designStorybook => 'Livro de histórias';

  @override
  String get designHeartLocket => 'Medalhão';

  @override
  String get designNightGarden => 'Jardim noturno';

  @override
  String get personalizeTitle => 'Deixe do seu jeito';

  @override
  String get personalizeBody => 'Só este celular muda. Seu amor mantém o próprio visual.';

  @override
  String get personalizeHint => 'Cores, quartos e postais, só para este celular.';

  @override
  String get personalizeOpen => 'Personalizar';

  @override
  String get previewHome => 'Início';

  @override
  String get previewPostcard => 'Postal';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Temas';

  @override
  String get themeBlush => 'Blush';

  @override
  String get themeLavender => 'Lavanda';

  @override
  String get themeSage => 'Sálvia';

  @override
  String get themeMidnight => 'Meia-noite';

  @override
  String get themePicnic => 'Piquenique pêssego';

  @override
  String get themeCafe => 'Café na chuva';

  @override
  String get themeRose => 'Jardim de rosas';

  @override
  String get themeStarglow => 'Brilho de estrelas';

  @override
  String get themeCherry => 'Cerejeira';

  @override
  String get themeOcean => 'Brisa do mar';

  @override
  String get themeAutumn => 'Cartas de outono';

  @override
  String get themeWinter => 'Brilho de inverno';

  @override
  String get frames => 'Postais';

  @override
  String get framePaper => 'Papel';

  @override
  String get frameHeart => 'Corações';

  @override
  String get framePearl => 'Pérolas';

  @override
  String get frameRibbon => 'Laço';

  @override
  String get brightness => 'Claro e escuro';

  @override
  String get brightnessSystem => 'Como no celular';

  @override
  String get brightnessLight => 'Claro';

  @override
  String get brightnessDark => 'Escuro';

  @override
  String get rooms => 'Fundos';

  @override
  String get roomTheme => 'Quarto do tema';

  @override
  String get roomDay => 'Quarto com luar à noite';

  @override
  String get roomDayBody => 'Das 19h às 6h, pelo relógio deste celular.';

  @override
  String get accent => 'Cor própria';

  @override
  String get accentNone => 'Cor do tema';

  @override
  String get accentUnfit => 'Essa cor ficaria difícil de ler aqui. Tente uma mais escura ou mais clara.';

  @override
  String get characters => 'Personagens';

  @override
  String get charactersBody => 'Seu mini você. Seu amor vê.';

  @override
  String get shortcuts => 'Atalhos';

  @override
  String get shortcutsBody =>
      'Aparecem primeiro no Início. Arraste para ordenar, deslize para a esquerda para remover.';

  @override
  String get shortcutAdd => 'Adicionar atalho';

  @override
  String get shortcutChange => 'Mudar atalhos';

  @override
  String get shortcutRemove => 'Remover';

  @override
  String get shortcutPick => 'Escolha seus favoritos';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count de $most lugares no Início';
  }

  @override
  String get ownTitle => 'Os seus';

  @override
  String get ownNew => 'Novo';

  @override
  String get ownPage => 'Seu próprio momento';

  @override
  String get ownPictures => 'Desenhos';

  @override
  String get ownEmoji => 'Emojis';

  @override
  String get ownAnyEmoji => 'Qualquer outro emoji';

  @override
  String get ownHint => 'Cozinhando';

  @override
  String get ownMade => 'Fixe no Início ou mude a ordem.';

  @override
  String get ownDeleteBody => 'Também sai do seu Início.';

  @override
  String get ownEdit => 'Editar momento';

  @override
  String get usualLength => 'Duração de sempre';

  @override
  String get favoriteReply => 'Resposta favorita';

  @override
  String get favoriteReplyNone => 'A que combinar';

  @override
  String get presets => 'Meus visuais';

  @override
  String presetsBody(int count, int limit) {
    return '$count de $limit salvos';
  }

  @override
  String get presetSave => 'Salvar este visual';

  @override
  String get presetName => 'Nome';

  @override
  String get presetRename => 'Renomear';

  @override
  String get presetDelete => 'Excluir';

  @override
  String presetOptions(String name) {
    return 'Opções de $name';
  }

  @override
  String presetLimit(int limit) {
    return 'Você tem $limit salvos. Um plano maior tem espaço para mais.';
  }

  @override
  String get presetReadOnly => 'Do seu plano anterior. Pode usar ou excluir.';

  @override
  String get presetDeleteBody => 'Só este visual salvo é apagado. O Moly continua como está.';

  @override
  String presetDeleteTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get schedule => 'Horários';

  @override
  String scheduleBody(int count) {
    return 'Muda para um visual salvo em certa hora do dia. Até $count.';
  }

  @override
  String get scheduleActive =>
      'Seus horários estão escolhendo o visual agora. O que aplicar aqui aparece quando os horários estiverem vazios.';

  @override
  String get scheduleAdd => 'Adicionar horário';

  @override
  String get scheduleNeedsPreset => 'Salve um visual primeiro';

  @override
  String get apply => 'Aplicar';

  @override
  String get applied => 'Salvo neste celular';

  @override
  String get reset => 'Redefinir';

  @override
  String get resetTitle => 'Redefinir o visual do Moly?';

  @override
  String get resetBody => 'Cores, quarto, postal e atalhos voltam ao início. Seus visuais salvos ficam.';

  @override
  String includedIn(String plan) {
    return 'Incluído no $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'Este visual usa algo do $plan. Você pode continuar olhando aqui.';
  }

  @override
  String get seePlans => 'Ver planos';

  @override
  String get plans => 'Planos';

  @override
  String get plansTitle => 'Escolham o que combina com vocês';

  @override
  String get plansBody => 'Tudo o que une vocês é grátis para os dois. Os planos só trazem mais jeitos de decorar.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Nada a pagar';

  @override
  String get planFreeBody => 'Todos os momentos, timers, respostas, conexão e privacidade. Os dois widgets com imagem.';

  @override
  String get planMonthly => 'Mensal';

  @override
  String get planYearly => 'Anual';

  @override
  String planInstead(String price, String before) {
    return '$price, em vez de $before por doze meses avulsos';
  }

  @override
  String planSave(int percent) {
    return 'Economize $percent%';
  }

  @override
  String get planOnce => 'Pague uma vez, é seu';

  @override
  String planOncePrice(String price) {
    return '$price uma vez';
  }

  @override
  String planPerMonth(String price) {
    return '$price por mês';
  }

  @override
  String planPerYear(String price) {
    return '$price por ano';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets designs de widget, $themes temas, $rooms quartos';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits roupas combinando, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(
      presets,
      locale: localeName,
      other: '$presets visuais salvos',
      one: '1 visual salvo',
    );
    return '$frames postais, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Cor própria e horários para seus visuais';

  @override
  String get planLifetime => 'Tudo do Pro, para sempre';

  @override
  String get planCovers => 'Vale para vocês dois';

  @override
  String planAll(String plan) {
    return 'Tudo do $plan';
  }

  @override
  String planMoreThemes(int count) {
    return 'Mais $count temas, cada um com seu quarto';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return 'Mais $frames postais e $outfits roupas estampadas';
  }

  @override
  String planMoreWidgets(int count) {
    return 'Mais $count designs de widget';
  }

  @override
  String planMorePresets(int count) {
    return 'Até $count visuais salvos';
  }

  @override
  String get planNoSubscription => 'Um pagamento, sem assinatura';

  @override
  String get planWidgets => 'Designs de widget';

  @override
  String get planCompare => 'Lado a lado';

  @override
  String get planCompareNote => 'O Lifetime tem tudo o que o Pro tem.';

  @override
  String get planRowMonth => 'Preço por mês';

  @override
  String get planRowYear => 'Preço por ano';

  @override
  String get planRowMoments => 'Momentos, respostas e conexão';

  @override
  String get planRowWidgets => 'Designs de widget';

  @override
  String get planRowThemes => 'Temas e quartos';

  @override
  String get planRowFrames => 'Postais';

  @override
  String get planRowPresets => 'Visuais salvos';

  @override
  String get planHas => 'sim';

  @override
  String get planHasNot => 'não';

  @override
  String get planOffShort => 'Ainda não está à venda. Os preços podem mudar.';

  @override
  String get planOpenPersonalize => 'Teste em Personalizar';

  @override
  String get planCurrent => 'Seu plano';

  @override
  String get planThroughPartner => 'Incluído pelo seu amor';

  @override
  String get planPending => 'Sua compra está esperando a loja.';

  @override
  String get planGrace => 'A loja não conseguiu renovar. Seu plano continua enquanto ela tenta.';

  @override
  String planCanceled(String date) {
    return 'Não vai renovar. É seu até $date.';
  }

  @override
  String planUntil(String date) {
    return 'Renova em $date.';
  }

  @override
  String get planEnded => 'Seu plano terminou. Suas escolhas ficam salvas e voltam se você renovar.';

  @override
  String planBuy(String plan) {
    return 'Assinar $plan';
  }

  @override
  String get planKeepFree => 'Continuar no Free';

  @override
  String get planOff => 'Ainda não está à venda. Já dá para testar cada visual em Personalizar.';

  @override
  String get planTest => 'Loja de teste. Sem dinheiro de verdade.';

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
  String get planRestore => 'Restaurar compras';

  @override
  String get planRestored => 'Suas compras estão em dia';

  @override
  String get planNothing => 'Nenhuma compra nesta conta';

  @override
  String get planTerms =>
      'As assinaturas renovam até você cancelar na sua loja, pelo menos um dia antes do próximo pagamento. A compra é sua. Seu amor está incluído enquanto vocês estiverem conectados.';

  @override
  String get planLifetimeNote => 'Já tem assinatura? Comprar o Lifetime não a cancela. Encerre na sua loja.';

  @override
  String get planLifetimeRunning =>
      'Você tem uma assinatura ativa. O Lifetime não a cancela, então encerre também na sua loja.';

  @override
  String get planNeedsAccount => 'Entre primeiro, para o plano ser seu';

  @override
  String get planTestTitle => 'Compra de teste';

  @override
  String planTestBody(String plan) {
    return 'Este é um servidor de teste. O $plan é ativado sem pagar.';
  }

  @override
  String get planPrivacy => 'Guardamos uma referência da compra e a data final, nenhum dado de pagamento.';

  @override
  String get settingsAppearance => 'Visual e widgets';

  @override
  String get settingsAccessibility =>
      'Tamanho do texto, contraste e movimento seguem os ajustes do celular. As cores do Moly são fáceis de ler em todos os temas.';

  @override
  String get settingsLicences => 'Licenças';

  @override
  String settingsVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get legalTerms => 'Termos de uso';

  @override
  String get legalPrivacy => 'Política de privacidade';

  @override
  String legalVersion(String date) {
    return 'Versão de $date';
  }

  @override
  String get legalKeep => 'Salvar ou enviar uma cópia';

  @override
  String get legalDraft => 'Isto é um rascunho. Faltam os dados entre colchetes duplos.';

  @override
  String agreeTerms(int age, String terms) {
    return 'Tenho pelo menos $age anos e aceito os $terms.';
  }

  @override
  String get agreeMissing => 'Marque a caixa para continuar';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get language => 'Idioma';

  @override
  String get legalEnglish => 'Este texto está só em inglês.';

  @override
  String get guide => 'Como o Moly funciona';

  @override
  String get guideSkip => 'Pular';

  @override
  String get guideNext => 'Próximo';

  @override
  String get guideHow => 'Me mostre como';

  @override
  String get guideOpen => 'Abrir Widgets';

  @override
  String get guideShareBody => 'Um toque mostra ao seu amor como você está.';

  @override
  String get guideLove => 'Mande um pouco de amor';

  @override
  String get guideLoveBody => 'Um abraço, um beijo ou só um oi.';

  @override
  String get guideHold => 'Toque e segure';

  @override
  String get guideHoldBody => 'Um espaço vazio da tela de início.';

  @override
  String get guideEdit => 'Toque no pincel';

  @override
  String get guideEditBody => 'Em alguns iPhones está escrito Edit.';

  @override
  String get guideMenu => 'Toque em Add Widget';

  @override
  String get guideMenuBody => 'É a primeira opção.';

  @override
  String get guideFind => 'Procure Moly';

  @override
  String get guideFindBody => 'Digite o nome e toque nele.';

  @override
  String get guideSize => 'Escolha um tamanho';

  @override
  String get guideSizeBody => 'Deslize e toque em Add Widget.';

  @override
  String get guideAdd => '“Adicionar widget”';

  @override
  String get guideAddBody => 'No Moly, na página Widgets.';

  @override
  String get guideAsk => 'Pôr na tela de início';

  @override
  String get guideAskBody => 'O celular pergunta uma vez. Só isso.';

  @override
  String get errorPlan => 'Isso não está no seu plano.';

  @override
  String get togetherFor => 'Juntos há';

  @override
  String get togetherSinceToday => 'Juntos desde hoje';

  @override
  String get today => 'hoje';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dias', one: '1 dia');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count anos', one: '1 ano');
    return '$_temp0';
  }

  @override
  String daysShort(int days) {
    return '$days d';
  }

  @override
  String yearsShort(int years) {
    return '$years a';
  }

  @override
  String yearsDaysShort(int years, int days) {
    return '$years a $days d';
  }

  @override
  String get anniversaryAdd => 'Adicionar aniversário';

  @override
  String get anniversaryChange => 'Mudar a data';

  @override
  String get anniversaryToday => 'Feliz aniversário de vocês';

  @override
  String get anniversaryTitle => 'Quando vocês se conheceram?';

  @override
  String anniversarySaved(String name) {
    return 'Salvo para você e $name';
  }

  @override
  String get anniversaryRemoved => 'O aniversário foi removido';

  @override
  String get remove => 'Remover';

  @override
  String get save => 'Salvar';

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
  String get errorLimit => 'Um momento pode durar no máximo 24 horas.';

  @override
  String get errorEnd => 'Essa hora já passou.';

  @override
  String get errorBillingOff => 'As compras ainda não estão ativas.';

  @override
  String get errorPurchase => 'Não conseguimos confirmar a compra. Nada mudou.';

  @override
  String get widgetDescription => 'O personagem do seu amor e o momento compartilhado. Muda quando o celular atualiza.';

  @override
  String get widgetOpen => 'Abrir Moly';

  @override
  String get hugSent => 'Abraço enviado';

  @override
  String get hiSent => 'Oi enviado';

  @override
  String sharedAt(String time) {
    return 'Compartilhado $time';
  }

  @override
  String togetherDays(int days) {
    return '$days dias juntos';
  }

  @override
  String togetherYears(int years) {
    return '$years anos juntos';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '$years anos e $days dias juntos';
  }

  @override
  String get agoAfter => '';

  @override
  String get widgetAsChosen => 'Como no Moly';

  @override
  String get widgetLook => 'Visual';

  @override
  String get widgetLookBody => 'Escolha um design e cores para este widget.';
}
