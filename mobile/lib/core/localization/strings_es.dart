// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class StringsEs extends Strings {
  StringsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Moly';

  @override
  String get tagline => 'Pequeños momentos de amor.';

  @override
  String get retry => 'Reintentar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Atrás';

  @override
  String get done => 'Listo';

  @override
  String get settings => 'Ajustes';

  @override
  String get signUpTitle => 'Únete a Moly';

  @override
  String get signInTitle => 'Hola de nuevo';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailHelp => 'Te enviaremos un código de 6 dígitos.';

  @override
  String get emailHelpMore => 'No necesitas contraseña.';

  @override
  String get clear => 'Borrar';

  @override
  String get emailInvalid => 'Eso no parece un correo electrónico.';

  @override
  String get sendCode => 'Enviar código';

  @override
  String get codeTitle => 'Revisa tu correo';

  @override
  String get codeHelp => 'Escribe el código de 6 dígitos que enviamos a';

  @override
  String get codeMissing => '¿No te llegó el código?';

  @override
  String get codeResend => 'Reenviar código';

  @override
  String get codeChangeEmail => 'Cambiar correo';

  @override
  String get nameTitle => '¿Cómo te llamas?';

  @override
  String get nameHelp => 'Elige el nombre que tu pareja\nverá en Moly.';

  @override
  String get nameLabel => 'Nombre o apodo';

  @override
  String get nameHint => 'Alex';

  @override
  String get nameLater => 'Puedes cambiarlo más tarde.';

  @override
  String get nameSubmit => 'Crear cuenta';

  @override
  String stepOf(int step, int count) {
    return '$step de $count';
  }

  @override
  String get codeLabel => 'Código de verificación';

  @override
  String get codeSubmit => 'Verificar correo';

  @override
  String get codeAgain => 'Enviar un código nuevo';

  @override
  String get codeResent => 'Un código nuevo está en camino';

  @override
  String get characterTitle => 'Tu mini yo';

  @override
  String get characterHint => 'Así te verá tu pareja en su teléfono.';

  @override
  String get nicknameLabel => 'Apodo';

  @override
  String get nicknameMissing => '¿Cómo te llama tu pareja?';

  @override
  String get optionBase => 'Personaje';

  @override
  String get optionSkin => 'Piel';

  @override
  String get optionHairColor => 'Pelo';

  @override
  String get optionOutfitColor => 'Ropa';

  @override
  String get outfitSets => 'Ropa con estampado';

  @override
  String get outfitSetsBody => 'Combina con los temas. Tu pareja ve lo que llevas.';

  @override
  String choiceLabel(String option, int number, int count) {
    return '$option $number de $count';
  }

  @override
  String get characterSave => 'Así soy yo';

  @override
  String get pairTitle => 'Encuéntrense';

  @override
  String get pairBody => 'Moly es solo para dos. Para conectar hace falta el sí de ambas partes.';

  @override
  String get pairCreate => 'Crear invitación';

  @override
  String get pairHaveCode => 'Tengo un código';

  @override
  String get pairCodeLabel => 'Código de invitación';

  @override
  String get pairCodeTitle => 'Enter your code';

  @override
  String get pairCodeJoin => 'Unirme';

  @override
  String get pairPlace => 'Your person';

  @override
  String get disconnectPending =>
      'La última conexión terminó en este teléfono. Deja Moly abierto hasta tener internet, para que termine en los dos.';

  @override
  String get needsPartnerTitle => 'Primero necesitas a tu pareja';

  @override
  String get inviteTitle => 'Invita a tu persona';

  @override
  String get inviteBody => 'Comparte este código. Sirve una vez, durante 15 minutos.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String inviteCodeSpoken(String code) {
    return 'Código de invitación $code';
  }

  @override
  String get inviteShare => 'Compartir el código';

  @override
  String inviteShareText(String code) {
    return 'Hice un mini yo para tu pantalla de inicio. ¿Conectamos en Moly? Mi código es $code';
  }

  @override
  String get inviteWaiting => 'Esperando a que escriba el código…';

  @override
  String get inviteCancel => 'Cancelar invitación';

  @override
  String get inviteClosedTitle => 'Esta invitación está cerrada';

  @override
  String get inviteClosedBody => 'Se usó, se canceló o caducó. No se compartió nada.';

  @override
  String get inviteFresh => 'Empezar de nuevo';

  @override
  String confirmTitle(String name) {
    return '¿Conectar con $name?';
  }

  @override
  String get confirmBody =>
      'Compartirán personajes, momentos y respuestas, y cuándo se enviaron. Quien mire un teléfono puede ver su widget.';

  @override
  String get confirmNoLocation => 'Sin ubicación ni última conexión';

  @override
  String get confirmAnytime => 'Desconecta cuando quieras';

  @override
  String get confirmYes => 'Confirmar';

  @override
  String get confirmNo => 'Rechazar';

  @override
  String confirmWaiting(String name) {
    return 'Dijiste que sí. Esperando a $name…';
  }

  @override
  String get you => 'Tú';

  @override
  String get togetherTitle => '¡Ya están juntos!';

  @override
  String get togetherBody => 'Este rincón junto a la ventana ya es de ustedes.';

  @override
  String get togetherHello => 'Enviar el primer hola';

  @override
  String get statusAwake => 'En pie';

  @override
  String get statusSleeping => 'Durmiendo';

  @override
  String get statusBusy => 'Ahora no puedo';

  @override
  String get statusMissingYou => 'Te extraño';

  @override
  String get statusFreeForCall => 'Disponible para llamar';

  @override
  String get statusUnknown => 'Un momento';

  @override
  String get statusNone => 'Nada compartido';

  @override
  String get sayAwake => '¡Ya en pie!';

  @override
  String get saySleeping => 'Buenas noches';

  @override
  String get sayBusy => 'Ahora no puedo';

  @override
  String get sayMissingYou => 'Te extraño';

  @override
  String get sayFreeForCall => '¿Hablamos?';

  @override
  String get sayOnMyWay => '¡Voy de camino!';

  @override
  String get sayTravelling => 'Estoy de viaje';

  @override
  String get sayNeedHug => 'Necesito un abrazo';

  @override
  String get sayLoveYou => 'Te quiero';

  @override
  String get sayEating => 'Estoy comiendo';

  @override
  String get sayNone => 'Aún no hay momentos';

  @override
  String get sayHug => '¡Un abrazo para ti!';

  @override
  String get sayHi => '¡Hola!';

  @override
  String get sayKiss => '¡Un beso para ti!';

  @override
  String get sayMissYouToo => '¡Yo también a ti!';

  @override
  String get sayFreeNow => '¡Ya puedo hablar!';

  @override
  String get gestureMissYouToo => 'Yo también a ti';

  @override
  String get gestureHug => 'Abrazo';

  @override
  String get gestureHi => 'Hola';

  @override
  String get gestureKiss => 'Beso';

  @override
  String get gestureFreeNow => 'Ya puedo';

  @override
  String get gestureBusyNow => 'Ahora no';

  @override
  String get sendMissYouToo => 'Yo también a ti';

  @override
  String get sendHug => 'Enviar abrazo';

  @override
  String get sendHi => 'Decir hola';

  @override
  String get sendKiss => 'Enviar un beso';

  @override
  String get sendFreeNow => 'Ya puedo hablar';

  @override
  String get sendBusyNow => 'Ahora no puedo';

  @override
  String receivedMissYouToo(String name) {
    return '$name también te extraña';
  }

  @override
  String receivedHi(String name) {
    return '$name te saluda';
  }

  @override
  String receivedHug(String name) {
    return '$name te envió un abrazo';
  }

  @override
  String receivedKiss(String name) {
    return '$name te envió un beso';
  }

  @override
  String receivedFreeNow(String name) {
    return '$name ya puede hablar';
  }

  @override
  String receivedBusyNow(String name) {
    return '$name ahora no puede';
  }

  @override
  String receivedUnknown(String name) {
    return '$name piensa en ti';
  }

  @override
  String until(String time) {
    return 'Hasta $time';
  }

  @override
  String lastUpdated(String time) {
    return 'Sin conexión · actualizado $time';
  }

  @override
  String sendLove(String name) {
    return 'Envía amor a $name';
  }

  @override
  String fromPartner(String name) {
    return 'De $name';
  }

  @override
  String sentTo(String name) {
    return 'Enviado a $name';
  }

  @override
  String get editCharacter => 'Editar mi personaje';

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
  String get pausedBanner => 'Compartir está en pausa. Reactívalo en Ajustes.';

  @override
  String personSpoken(String name, String status, String when) {
    return '$name. $status. $when';
  }

  @override
  String get widgetHide => 'Ocultar en este teléfono';

  @override
  String get settingsPrivacy => 'Compartir';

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
      'Retira lo que compartes ahora y detiene los momentos nuevos. Tu pareja solo ve tu personaje.';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String disconnect(String name) {
    return 'Desconectar de $name';
  }

  @override
  String disconnectTitle(String name) {
    return '¿Desconectar de $name?';
  }

  @override
  String get disconnectBody =>
      'Dejan de compartir y los momentos se borran. Su teléfono puede mostrar la última imagen hasta actualizarse. Para volver a conectar hace falta otro sí de ambas partes.';

  @override
  String get disconnectYes => 'Desconectar';

  @override
  String get logOut => 'Cerrar sesión';

  @override
  String get deleteAccount => 'Eliminar mi cuenta';

  @override
  String get deleteTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteBody =>
      'La conexión termina al instante para ambas partes y se cierra tu sesión en todas partes. A los 7 días se borran tu correo, tu personaje y todo lo demás.\n\n¿Cambiaste de idea? Inicia sesión antes y tu cuenta se queda. Tendrán que conectar de nuevo.';

  @override
  String get deleteSendCode => 'Enviarme un código';

  @override
  String get deleteCodeSent => 'Enviamos un código a tu correo. Escríbelo para eliminar tu cuenta.';

  @override
  String get deleteDone => 'Tu cuenta se borrará en 7 días. Inicia sesión antes para conservarla.';

  @override
  String get deleteCancelled => '¡Hola de nuevo! Tu cuenta se queda.';

  @override
  String get errorOffline => 'Parece que no hay conexión. Inténtalo en un momento.';

  @override
  String get errorNotSent => 'No se pudo compartir. No se envió nada, inténtalo de nuevo.';

  @override
  String get errorCode => 'El código es incorrecto o ha caducado.';

  @override
  String get errorTooMany => 'Demasiados intentos. Espera unos minutos.';

  @override
  String get errorSlow => 'Está tardando más de lo normal, revisa tu correo';

  @override
  String get errorMail => 'No pudimos enviar el correo. Inténtalo pronto.';

  @override
  String get errorInviteClosed => 'Ese código ya no funciona. Pide uno nuevo.';

  @override
  String get errorOwnInvite => 'Es tu propio código. Envíaselo a tu pareja.';

  @override
  String get errorAlreadyPaired => 'Una de las dos personas ya está conectada con alguien.';

  @override
  String get errorPaused => 'Compartir está en pausa. Reactívalo primero en Ajustes.';

  @override
  String get errorMomentPassed => 'Ese momento ya pasó.';

  @override
  String get errorStatusChanged => 'Tu momento cambió en otro teléfono. Míralo e inténtalo de nuevo.';

  @override
  String get errorOther => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get welcomeTitle => 'Un poco más cerca,\ntambién a distancia.';

  @override
  String get welcomeBody => 'Envía un suave «te extraño» directo a la pantalla de inicio de tu pareja.';

  @override
  String get welcomeGuest => 'Entrar como invitado';

  @override
  String get welcomeStart => 'Crear cuenta';

  @override
  String get welcomeHaveAccount => '¿Ya tienes cuenta?';

  @override
  String get welcomeSignIn => 'Inicia sesión';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabWidgets => 'Widgets';

  @override
  String get tabPersonalize => 'Personalizar';

  @override
  String previewPartner(String name) {
    return '$name, tu pareja en esta prueba';
  }

  @override
  String previewWith(String name) {
    return 'Prueba con $name';
  }

  @override
  String get previewNote => 'No se envía nada.';

  @override
  String get previewNext => 'Ver otra';

  @override
  String get previewConnect => 'Conectar con mi pareja';

  @override
  String get previewOnly => 'Solo una prueba · No se envió nada';

  @override
  String get previewReset => 'Reiniciar prueba';

  @override
  String get previewExit => 'Salir de la prueba';

  @override
  String get previewSettings => 'Prueba';

  @override
  String get previewHelp => 'Estás mirando sin cuenta. Lo que pruebes se queda en este teléfono.';

  @override
  String get previewContinue => 'Seguir mirando';

  @override
  String get needsPartnerBody =>
      'Esta parte los necesita a los dos. Invita a tu persona y sus momentos y abrazos llegarán de un teléfono al otro.';

  @override
  String get needsAccountTitle => '¿Vamos en serio?';

  @override
  String get needsAccountBody =>
      'Crea una cuenta o inicia sesión y luego invita a tu persona. Nada de la prueba se envía.';

  @override
  String get explore => 'Mirar primero';

  @override
  String get keepLookTitle => '¿Conservar el aspecto de la prueba?';

  @override
  String get keepLookBody => 'Elegiste colores y una habitación mientras mirabas. ¿Los usamos también en esta cuenta?';

  @override
  String get keepLookYes => 'Conservar';

  @override
  String get keepLookNo => 'Empezar de cero';

  @override
  String get statusInMeeting => 'En una reunión';

  @override
  String get statusStudying => 'Estudiando';

  @override
  String get statusFocusing => 'Concentración';

  @override
  String get statusOnMyWay => 'De camino';

  @override
  String get statusTravelling => 'De viaje';

  @override
  String get statusTakingBreak => 'Haciendo una pausa';

  @override
  String get statusNeedHug => 'Necesito un abrazo';

  @override
  String get statusThinkingOfYou => 'Pensando en ti';

  @override
  String get statusLoveYou => 'Te quiero';

  @override
  String get statusEating => 'Comiendo';

  @override
  String get statusWorkingOut => 'Haciendo ejercicio';

  @override
  String get statusWatching => 'Viendo una serie';

  @override
  String get statusGaming => 'Jugando';

  @override
  String get statusUnwell => 'No me siento bien';

  @override
  String get agoNow => 'Ahora mismo';

  @override
  String agoSeconds(int count) {
    return 'hace $count s';
  }

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'hace $count min', one: 'hace 1 min');
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'hace $count h', one: 'hace 1 h');
    return '$_temp0';
  }

  @override
  String get agoYesterday => 'Ayer';

  @override
  String agoSecondsSpoken(int count) {
    return 'hace $count segundos';
  }

  @override
  String agoMinutesSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count minutos',
      one: 'hace 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String agoHoursSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'hace $count horas', one: 'hace 1 hora');
    return '$_temp0';
  }

  @override
  String timeLeft(String time) {
    return 'Quedan $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'mañana $time';
  }

  @override
  String get momentsTitle => 'Momentos';

  @override
  String get groupTogether => 'Juntos';

  @override
  String get groupFocus => 'Concentración';

  @override
  String get groupDaily => 'Cada día';

  @override
  String get yourMoment => 'Tu momento';

  @override
  String get shareMoment => 'Comparte un momento';

  @override
  String get firstMoment => 'Comparte tu primer momento';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get shareMissingYou => 'Te extraño';

  @override
  String get shareFreeForCall => '¿Hablamos?';

  @override
  String get shareSleeping => 'Buenas noches';

  @override
  String get shareWatching => 'Una serie';

  @override
  String get shareUnwell => 'Malestar';

  @override
  String get nothingYet => 'Aún no hay momentos';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String get howLong => '¿Durante cuánto?';

  @override
  String get untilWhen => '¿Hasta cuándo?';

  @override
  String get custom => 'Otro';

  @override
  String get customMinutes => 'Minutos, de 5 a 1440';

  @override
  String visibleTo(String time, String name) {
    return 'Hasta $time · visible para $name';
  }

  @override
  String get share => 'Compartir';

  @override
  String addMinutes(int count) {
    return '+$count min';
  }

  @override
  String get changeEnd => 'Cambiar la hora final';

  @override
  String get endNow => 'Terminar ahora';

  @override
  String replaceTitle(String moment) {
    return '¿Reemplazar «$moment»?';
  }

  @override
  String replaceBody(String name, String next) {
    return 'Se comparte un momento cada vez. $name verá «$next» en su lugar.';
  }

  @override
  String get replaceYes => 'Reemplazar';

  @override
  String endTitle(String moment) {
    return 'End “$moment”?';
  }

  @override
  String endBody(String name) {
    return '$name won’t see it any more.';
  }

  @override
  String get endedNote => 'Momento terminado';

  @override
  String get gestureHide => 'Hide';

  @override
  String endMovedNote(String time) {
    return 'Ahora hasta $time';
  }

  @override
  String get widgetsTitle => 'Widgets';

  @override
  String widgetsBody(String name) {
    return '$name en tu pantalla de inicio. La imagen cambia cuando tu teléfono se actualiza, y eso puede tardar.';
  }

  @override
  String get widgetAdd => 'Añadir widget';

  @override
  String get widgetCustomize => 'Personalizar widget';

  @override
  String get widgetLater => 'Quizá luego';

  @override
  String get widgetSmall => 'Pequeño';

  @override
  String get widgetWide => 'Ancho';

  @override
  String get widgetSize => 'Tamaño';

  @override
  String get widgetColor => 'Color';

  @override
  String get widgetSignature => 'Original';

  @override
  String get widgetMatchApp => 'Como la app';

  @override
  String get widgetMatchMoment => 'Como el momento';

  @override
  String get widgetOnHome => 'En tu pantalla de inicio';

  @override
  String get widgetNew => 'Widget nuevo';

  @override
  String get widgetDesign => 'Diseño';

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
  String get widgetApplied => 'Guardado. Tu widget se está redibujando.';

  @override
  String get widgetAsked => 'Tu teléfono pregunta si quieres añadirlo.';

  @override
  String get widgetPlaced => 'Ya está en tu pantalla de inicio';

  @override
  String get widgetManual =>
      '1. Mantén pulsado un hueco libre de la pantalla de inicio.\n2. Toca Widgets y busca Moly.\n3. Arrastra un widget a donde quieras.\nDespués elige aquí su diseño.';

  @override
  String get widgetManualIos =>
      'Tus widgets llevan el aspecto que elijas aquí. Para cambiar solo uno, mantenlo pulsado y toca Edit Widget.';

  @override
  String get widgetManualTitle => 'Añádelo tú';

  @override
  String get widgetName => 'Mostrar apodo';

  @override
  String get widgetDays => 'Mostrar aniversario';

  @override
  String get widgetDaysBody => 'En el widget ancho';

  @override
  String get widgetCalm => 'Menos decoración';

  @override
  String get widgetHideBody =>
      'Cada widget de Moly muestra un corazón en lugar de tu pareja. Sigues compartiendo como siempre.';

  @override
  String widgetHint(String name) {
    return 'Mira a $name sin abrir Moly.';
  }

  @override
  String get designPinkHeart => 'Corazón rosa';

  @override
  String get designMoonlight => 'Luz de luna';

  @override
  String get designBloom => 'En flor';

  @override
  String get designPostcard => 'Postal';

  @override
  String get designSimple => 'Sencillo';

  @override
  String get designWindowSeat => 'Junto a la ventana';

  @override
  String get designLoveLetter => 'Carta de amor';

  @override
  String get designStorybook => 'Cuento';

  @override
  String get designHeartLocket => 'Relicario';

  @override
  String get designNightGarden => 'Jardín nocturno';

  @override
  String get personalizeTitle => 'Hazlo tuyo';

  @override
  String get personalizeBody => 'Solo cambia este teléfono. Tu pareja conserva su aspecto.';

  @override
  String get personalizeHint => 'Colores, habitaciones y postales, solo para este teléfono.';

  @override
  String get personalizeOpen => 'Personalizar';

  @override
  String get previewHome => 'Inicio';

  @override
  String get previewPostcard => 'Postal';

  @override
  String get previewWidget => 'Widget';

  @override
  String get themes => 'Temas';

  @override
  String get themeBlush => 'Rubor';

  @override
  String get themeLavender => 'Lavanda';

  @override
  String get themeSage => 'Salvia';

  @override
  String get themeMidnight => 'Medianoche';

  @override
  String get themePicnic => 'Pícnic melocotón';

  @override
  String get themeCafe => 'Café y lluvia';

  @override
  String get themeRose => 'Rosaleda';

  @override
  String get themeStarglow => 'Estrellas';

  @override
  String get themeCherry => 'Flor de cerezo';

  @override
  String get themeOcean => 'Brisa marina';

  @override
  String get themeAutumn => 'Cartas de otoño';

  @override
  String get themeWinter => 'Brillo invernal';

  @override
  String get frames => 'Postales';

  @override
  String get framePaper => 'Papel';

  @override
  String get frameHeart => 'Corazones';

  @override
  String get framePearl => 'Perlas';

  @override
  String get frameRibbon => 'Lazo';

  @override
  String get brightness => 'Claro y oscuro';

  @override
  String get brightnessSystem => 'Como mi teléfono';

  @override
  String get brightnessLight => 'Claro';

  @override
  String get brightnessDark => 'Oscuro';

  @override
  String get rooms => 'Fondos';

  @override
  String get roomTheme => 'El del tema';

  @override
  String get roomDay => 'Habitación con luna por la noche';

  @override
  String get roomDayBody => 'De 19:00 a 6:00, según el reloj de este teléfono.';

  @override
  String get accent => 'Color propio';

  @override
  String get accentNone => 'Color del tema';

  @override
  String get accentUnfit => 'Ese color se leería mal aquí. Prueba uno más oscuro o más claro.';

  @override
  String get characters => 'Personajes';

  @override
  String get charactersBody => 'Tu mini yo. Tu pareja lo ve.';

  @override
  String get shortcuts => 'Atajos';

  @override
  String get shortcutsBody => 'Salen primero en Inicio. Arrastra para ordenar, desliza a la izquierda para quitar.';

  @override
  String get shortcutAdd => 'Añadir atajo';

  @override
  String get shortcutChange => 'Cambiar atajos';

  @override
  String get shortcutRemove => 'Quitar';

  @override
  String get shortcutPick => 'Elige tus favoritos';

  @override
  String shortcutPickBody(int count, int most) {
    return '$count de $most lugares en Inicio';
  }

  @override
  String get ownTitle => 'Los tuyos';

  @override
  String get ownNew => 'Nuevo';

  @override
  String get ownPage => 'Tu propio momento';

  @override
  String get ownPictures => 'Dibujos';

  @override
  String get ownEmoji => 'Emojis';

  @override
  String get ownAnyEmoji => 'Cualquier otro emoji';

  @override
  String get ownHint => 'Cocinando';

  @override
  String get ownMade => 'Fíjalo en Inicio o cambia el orden.';

  @override
  String get ownDeleteBody => 'También desaparece de tu Inicio.';

  @override
  String get ownEdit => 'Editar momento';

  @override
  String get usualLength => 'Duración habitual';

  @override
  String get favoriteReply => 'Respuesta favorita';

  @override
  String get favoriteReplyNone => 'La que mejor quede';

  @override
  String get presets => 'Mis estilos';

  @override
  String presetsBody(int count, int limit) {
    return '$count de $limit guardados';
  }

  @override
  String get presetSave => 'Guardar este estilo';

  @override
  String get presetName => 'Nombre';

  @override
  String get presetRename => 'Cambiar nombre';

  @override
  String get presetDelete => 'Eliminar';

  @override
  String presetOptions(String name) {
    return 'Opciones de $name';
  }

  @override
  String presetLimit(int limit) {
    return 'Tienes $limit guardados. Un plan mayor tiene sitio para más.';
  }

  @override
  String get presetReadOnly => 'De tu plan anterior. Puedes usarlo o eliminarlo.';

  @override
  String get presetDeleteBody => 'Solo se borra este estilo guardado. Moly se queda como está.';

  @override
  String presetDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get schedule => 'Horario';

  @override
  String scheduleBody(int count) {
    return 'Cambia a un estilo guardado a cierta hora. Hasta $count.';
  }

  @override
  String get scheduleActive =>
      'Tu horario elige el estilo ahora mismo. Lo que apliques aquí se verá cuando el horario esté vacío.';

  @override
  String get scheduleAdd => 'Añadir una hora';

  @override
  String get scheduleNeedsPreset => 'Guarda primero un estilo';

  @override
  String get apply => 'Aplicar';

  @override
  String get applied => 'Guardado en este teléfono';

  @override
  String get reset => 'Restablecer';

  @override
  String get resetTitle => '¿Restablecer el aspecto de Moly?';

  @override
  String get resetBody => 'Colores, habitación, postal y atajos vuelven al principio. Tus estilos guardados se quedan.';

  @override
  String includedIn(String plan) {
    return 'Incluido en $plan';
  }

  @override
  String lockedApply(String plan) {
    return 'Este estilo usa algo de $plan. Puedes seguir mirándolo aquí.';
  }

  @override
  String get seePlans => 'Ver planes';

  @override
  String get plans => 'Planes';

  @override
  String get plansTitle => 'Elijan el que les quede bien';

  @override
  String get plansBody =>
      'Todo lo que los une es gratis para ambas partes. Los planes solo añaden más formas de decorar.';

  @override
  String get planNameFree => 'Free';

  @override
  String get planNamePlus => 'Plus';

  @override
  String get planNamePro => 'Pro';

  @override
  String get planNameLifetime => 'Lifetime';

  @override
  String get planFree => 'Sin pagar nada';

  @override
  String get planFreeBody =>
      'Todos los momentos, temporizadores, respuestas, conexión y privacidad. Los dos widgets con imagen.';

  @override
  String get planMonthly => 'Mensual';

  @override
  String get planYearly => 'Anual';

  @override
  String planInstead(String price, String before) {
    return '$price, en vez de $before por doce meses sueltos';
  }

  @override
  String planSave(int percent) {
    return 'Ahorra $percent %';
  }

  @override
  String get planOnce => 'Pagas una vez y es tuyo';

  @override
  String planOncePrice(String price) {
    return '$price una vez';
  }

  @override
  String planPerMonth(String price) {
    return '$price al mes';
  }

  @override
  String planPerYear(String price) {
    return '$price al año';
  }

  @override
  String planLine(int widgets, int themes, int rooms) {
    return '$widgets diseños de widget, $themes temas, $rooms habitaciones';
  }

  @override
  String planLineMore(int frames, int outfits, int presets) {
    String _temp0 = intl.Intl.pluralLogic(outfits, locale: localeName, other: '$outfits conjuntos a juego, ', zero: '');
    String _temp1 = intl.Intl.pluralLogic(
      presets,
      locale: localeName,
      other: '$presets estilos guardados',
      one: '1 estilo guardado',
    );
    return '$frames postales, $_temp0$_temp1';
  }

  @override
  String get planCustom => 'Color propio y un horario para tus estilos';

  @override
  String get planLifetime => 'Todo lo de Pro, para siempre';

  @override
  String get planCovers => 'Vale para los dos';

  @override
  String planAll(String plan) {
    return 'Todo lo de $plan';
  }

  @override
  String planMoreThemes(int count) {
    return '$count temas más, cada uno con su habitación';
  }

  @override
  String planMoreThings(int frames, int outfits) {
    return '$frames postales más y $outfits conjuntos estampados';
  }

  @override
  String planMoreWidgets(int count) {
    return '$count diseños de widget más';
  }

  @override
  String planMorePresets(int count) {
    return 'Hasta $count estilos guardados';
  }

  @override
  String get planNoSubscription => 'Un solo pago, sin suscripción';

  @override
  String get planWidgets => 'Diseños de widget';

  @override
  String get planCompare => 'Lado a lado';

  @override
  String get planCompareNote => 'Lifetime tiene todo lo que tiene Pro.';

  @override
  String get planRowMonth => 'Precio al mes';

  @override
  String get planRowYear => 'Precio al año';

  @override
  String get planRowMoments => 'Momentos, respuestas y conexión';

  @override
  String get planRowWidgets => 'Diseños de widget';

  @override
  String get planRowThemes => 'Temas y habitaciones';

  @override
  String get planRowFrames => 'Postales';

  @override
  String get planRowPresets => 'Estilos guardados';

  @override
  String get planHas => 'sí';

  @override
  String get planHasNot => 'no';

  @override
  String get planOffShort => 'Aún no está a la venta. Los precios pueden cambiar.';

  @override
  String get planOpenPersonalize => 'Pruébalo en Personalizar';

  @override
  String get planCurrent => 'Tu plan';

  @override
  String get planThroughPartner => 'Incluido gracias a tu pareja';

  @override
  String get planPending => 'Tu compra espera a la tienda.';

  @override
  String get planGrace => 'La tienda no pudo renovar. Tu plan sigue mientras lo intenta.';

  @override
  String planCanceled(String date) {
    return 'No se renovará. Es tuyo hasta el $date.';
  }

  @override
  String planUntil(String date) {
    return 'Se renueva el $date.';
  }

  @override
  String get planEnded => 'Tu plan terminó. Tus elecciones se guardan y vuelven si renuevas.';

  @override
  String planBuy(String plan) {
    return 'Obtener $plan';
  }

  @override
  String get planKeepFree => 'Seguir con Free';

  @override
  String get planOff => 'Aún no está a la venta. Ya puedes probar cada estilo en Personalizar.';

  @override
  String get planTest => 'Tienda de prueba. Sin dinero real.';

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
  String get planRestored => 'Tus compras están al día';

  @override
  String get planNothing => 'No hay compras en esta cuenta';

  @override
  String get planTerms =>
      'Las suscripciones se renuevan hasta que las canceles en tu tienda, al menos un día antes del próximo pago. La compra es tuya. Tu pareja está incluida mientras estén conectados.';

  @override
  String get planLifetimeNote => '¿Ya tienes una suscripción? Comprar Lifetime no la cancela. Termínala en tu tienda.';

  @override
  String get planLifetimeRunning =>
      'Tienes una suscripción activa. Lifetime no la cancela, así que termínala también en tu tienda.';

  @override
  String get planNeedsAccount => 'Inicia sesión primero, para que el plan sea tuyo';

  @override
  String get planTestTitle => 'Compra de prueba';

  @override
  String planTestBody(String plan) {
    return 'Este es un servidor de prueba. $plan se activa sin pagar.';
  }

  @override
  String get planPrivacy => 'Guardamos una referencia de tu compra y su fecha final, ningún dato de pago.';

  @override
  String get settingsAppearance => 'Aspecto y widgets';

  @override
  String get settingsAccessibility =>
      'El tamaño del texto, el contraste y el movimiento siguen los ajustes de tu teléfono. Los colores de Moly se leen bien en todos los temas.';

  @override
  String get settingsLicences => 'Licencias';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get legalTerms => 'Términos de uso';

  @override
  String get legalPrivacy => 'Política de privacidad';

  @override
  String legalVersion(String date) {
    return 'Versión del $date';
  }

  @override
  String get legalKeep => 'Guardar o compartir una copia';

  @override
  String get legalDraft => 'Es un borrador. Aún faltan los datos entre corchetes dobles.';

  @override
  String agreeTerms(int age, String terms) {
    return 'Tengo al menos $age años y acepto los $terms.';
  }

  @override
  String get agreeMissing => 'Marca la casilla para continuar';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get language => 'Idioma';

  @override
  String get legalEnglish => 'Este texto solo está en inglés.';

  @override
  String get guide => 'Cómo funciona Moly';

  @override
  String get guideSkip => 'Omitir';

  @override
  String get guideNext => 'Siguiente';

  @override
  String get guideHow => 'Enséñame cómo';

  @override
  String get guideOpen => 'Abrir Widgets';

  @override
  String get guideShareBody => 'Un toque le dice a tu pareja cómo estás.';

  @override
  String get guideLove => 'Envía un poco de amor';

  @override
  String get guideLoveBody => 'Un abrazo, un beso o solo un hola.';

  @override
  String get guideHold => 'Mantén pulsado';

  @override
  String get guideHoldBody => 'Un hueco libre de tu pantalla de inicio.';

  @override
  String get guideEdit => 'Toca el pincel';

  @override
  String get guideEditBody => 'En algunos iPhone pone Edit.';

  @override
  String get guideMenu => 'Toca Add Widget';

  @override
  String get guideMenuBody => 'Es la primera opción.';

  @override
  String get guideFind => 'Busca Moly';

  @override
  String get guideFindBody => 'Escribe el nombre y tócalo.';

  @override
  String get guideSize => 'Elige un tamaño';

  @override
  String get guideSizeBody => 'Desliza y toca Add Widget.';

  @override
  String get guideAdd => 'Toca «Añadir widget»';

  @override
  String get guideAddBody => 'En Moly, en la página Widgets.';

  @override
  String get guideAsk => 'Añadir a la pantalla';

  @override
  String get guideAskBody => 'Tu teléfono pregunta una vez. Eso es todo.';

  @override
  String get errorPlan => 'Eso no está en tu plan.';

  @override
  String get togetherFor => 'Juntos desde hace';

  @override
  String get togetherSinceToday => 'Juntos desde hoy';

  @override
  String get today => 'hoy';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count días', one: '1 día');
    return '$_temp0';
  }

  @override
  String years(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count años', one: '1 año');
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
  String get anniversaryAdd => 'Añadir aniversario';

  @override
  String get anniversaryChange => 'Cambiar la fecha';

  @override
  String get anniversaryToday => 'Feliz aniversario';

  @override
  String get anniversaryTitle => '¿Cuándo se conocieron?';

  @override
  String anniversarySaved(String name) {
    return 'Guardado para ti y $name';
  }

  @override
  String get anniversaryRemoved => 'Tu aniversario se ha quitado';

  @override
  String get remove => 'Quitar';

  @override
  String get save => 'Guardar';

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
  String get errorLimit => 'Un momento puede durar 24 horas como máximo.';

  @override
  String get errorEnd => 'Esa hora ya pasó.';

  @override
  String get errorBillingOff => 'Las compras aún no están activadas.';

  @override
  String get errorPurchase => 'No pudimos confirmar esa compra. Nada ha cambiado.';

  @override
  String get widgetDescription =>
      'El personaje de tu pareja y el momento que compartió. Cambia cuando tu teléfono se actualiza.';

  @override
  String get widgetOpen => 'Abrir Moly';

  @override
  String get hugSent => 'Abrazo enviado';

  @override
  String get hiSent => 'Saludo enviado';

  @override
  String sharedAt(String time) {
    return 'Compartido $time';
  }

  @override
  String togetherDays(int days) {
    return '$days días juntos';
  }

  @override
  String togetherYears(int years) {
    return '$years años juntos';
  }

  @override
  String togetherYearsDays(int years, int days) {
    return '$years años y $days días juntos';
  }

  @override
  String get agoAfter => '';

  @override
  String get widgetAsChosen => 'Como en Moly';

  @override
  String get widgetLook => 'Aspecto';

  @override
  String get widgetLookBody => 'Elige un diseño y colores para este widget.';
}
