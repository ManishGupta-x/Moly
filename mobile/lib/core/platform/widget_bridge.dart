import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../character_art.dart';
import '../model/models.dart';
import '../network/api_client.dart';

enum WidgetSize { small, medium }

/// How one widget on the home screen looks. Two widgets next to each other may differ.
@immutable
class WidgetLook {
  const WidgetLook({
    this.design = 'pink_heart',
    this.color = signature,
    this.showName = true,
    this.showDays = true,
    this.calm = false,
  });

  WidgetLook.fromJson(Map<dynamic, dynamic> json)
    : design = json['design'] as String? ?? 'pink_heart',
      color = json['color'] as String? ?? signature,
      showName = json['showName'] as bool? ?? true,
      showDays = json['showDays'] as bool? ?? true,
      calm = json['calm'] as bool? ?? false;

  /// The colours the design was painted in.
  static const signature = 'signature';
  static const matchApp = 'app';
  static const matchMoment = 'moment';

  final String design;

  /// One of the three above, or the id of a palette.
  final String color;
  final bool showName;

  /// How long the two have been together. Only the wide widget has room for it.
  final bool showDays;

  /// Only the character on a plain colour.
  final bool calm;

  Json toJson() => {'design': design, 'color': color, 'showName': showName, 'showDays': showDays, 'calm': calm};

  WidgetLook copyWith({String? design, String? color, bool? showName, bool? showDays, bool? calm}) => WidgetLook(
    design: design ?? this.design,
    color: color ?? this.color,
    showName: showName ?? this.showName,
    showDays: showDays ?? this.showDays,
    calm: calm ?? this.calm,
  );

  @override
  bool operator ==(Object other) => other is WidgetLook && mapEquals(other.toJson(), toJson());

  @override
  int get hashCode => Object.hash(design, color, showName, showDays, calm);
}

/// A widget that is on the home screen right now.
@immutable
class PlacedWidget {
  PlacedWidget.fromJson(Map<dynamic, dynamic> json)
    : id = json['id'] as int,
      size = WidgetSize.values.byName(json['size'] as String),
      look = WidgetLook.fromJson(json);

  final int id;
  final WidgetSize size;
  final WidgetLook look;
}

/// Talks to the native home-screen widget. Native code keeps working while Flutter isn't running, so it gets
/// its own display snapshot, its own token, which can only read that and send a hug, and finished pictures of the partner.
class WidgetBridge {
  const WidgetBridge();

  static const _channel = MethodChannel('moly/widget');

  /// Changes reach the widget in the order they were made, so clearing always wins over an older redraw.
  static Future<void> _queue = Future.value();

  static Future<void> _inOrder(Future<void> Function() change) =>
      _queue = _queue.then((_) => change(), onError: (_) => change());

  /// Saves what the widget shows and asks the system to redraw it.
  Future<void> show(Pair pair) => _inOrder(() async {
    await _drawPartner(pair.partner.look);
    await _invoke<void>('show', {
      'snapshot': jsonEncode({
        'pairId': pair.id,
        'revision': pair.revision,
        'serverTime': pair.raw['serverTime'],
        'togetherSince': pair.raw['togetherSince'],
        'partner': pair.raw['partner'],
        'reaction': pair.raw['reaction'],
      }),
    });
  });

  Future<void> saveToken(String token) =>
      _inOrder(() => _invoke<void>('saveToken', {'token': token, 'baseUrl': apiBaseUrl}));

  /// Where Apple can reach this phone and its widget, or Google this phone, for a quiet "there is news", as far as they
  /// have told. Null where that isn't possible, like on a phone without Google.
  Future<Json?> get addresses async => (await _invoke<Map<dynamic, dynamic>>('addresses'))?.cast<String, dynamic>();

  /// Whether this phone shows notifications, see Notices. Null where there are none, like on a phone without Google.
  Future<Json?> get notices async => (await _invoke<Map<dynamic, dynamic>>('notices'))?.cast<String, dynamic>();

  /// Brings up the phone's own question when they are switched on for the first time. Answers like [notices].
  Future<Json?> setNotices({required bool on, required bool detail}) async =>
      (await _invoke<Map<dynamic, dynamic>>('setNotices', {'on': on, 'detail': detail}))?.cast<String, dynamic>();

  /// The page to begin with when Moly was closed and somebody tapped a notification. Null otherwise, the second time, and
  /// on Android, where its address leads there.
  Future<String?> get openedByNotice => _invoke<String>('openedByNotice');

  /// The place in the phone's settings where a no can be taken back.
  Future<void> openNoticeSettings() => _invoke('openNoticeSettings');

  /// A page outside of Moly, such as the store's own one about subscriptions.
  Future<void> openPage(String address) => _invoke('openPage', {'address': address});

  /// Where the phone is, like `Asia/Kolkata`. It decides when a day begins. Null where nobody can tell.
  Future<String?> get timeZone => _invoke<String>('timeZone');

  /// Calls [onNews] when a push arrives while the app is open. When it isn't, the widget's side handles it alone.
  void listen({required void Function() onNews, required void Function() onAddresses}) =>
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'news') onNews();
        if (call.method == 'addresses') onAddresses();
      });

  /// Removes the partner from every widget and ends its background access.
  Future<void> clear() => _inOrder(() => _invoke<void>('clear'));

  /// This gesture isn't shown any more, also when the widget fetches it again.
  Future<void> putAway(String gesture) => _inOrder(() => _invoke<void>('putAway', {'gesture': gesture}));

  Future<bool> get hidden async => await _invoke<bool>('isHidden') ?? false;
  Future<void> setHidden(bool hidden) => _invoke('setHidden', {'hidden': hidden});

  /// Android can offer to place the widget. False where that isn't possible (iOS, some launchers). True only means
  /// that the phone is asking. [placed] knows whether it ended up on the home screen.
  Future<bool> offerToPlace(WidgetSize size, WidgetLook look) async =>
      await _invoke<bool>('place', {'size': size.name, ...look.toJson()}) ?? false;

  /// iPhone: what every widget wears that has no look of its own from *Edit Widget*. Null on Android, where each
  /// widget has its own.
  Future<WidgetLook?> get chosen async {
    final look = await _invoke<Map<dynamic, dynamic>>('look');
    return look == null ? null : WidgetLook.fromJson(look);
  }

  /// iPhone: gives them this look.
  Future<void> choose(WidgetLook look) => _inOrder(() => _invoke<void>('place', look.toJson()));

  /// Null on iPhone, where the system itself edits each widget.
  Future<List<PlacedWidget>?> placed() async {
    final widgets = await _invoke<List<dynamic>>('placed');
    return widgets?.map((json) => PlacedWidget.fromJson(json as Map<dynamic, dynamic>)).toList();
  }

  Future<void> setLook(int id, WidgetLook look) =>
      _inOrder(() => _invoke<void>('setLook', {'id': id, ...look.toJson()}));

  /// What "match my app" means right now, and up to which plan designs may be drawn.
  Future<void> setDisplay(Json display) =>
      _inOrder(() => _invoke<void>('setDisplay', {'display': jsonEncode(display)}));

  /// An empty file next to the pictures. Its name changes when the characters are painted differently, so that widgets
  /// get them too. 2: the strong colours (D27).
  static const _drawn = '.drawn-2';

  /// The widget only ever shows ready-made pictures: one PNG per pose for the partner's current look.
  Future<void> _drawPartner(Look look) async {
    final root = await _invoke<String>('artDirectory');
    if (root == null) return;
    final folder = Directory('$root/${look.key}');
    // An update of the app can bring poses that the folder from before doesn't have, or the same ones drawn anew.
    final needed = [_drawn, for (final pose in Pose.values) '${pose.asset}.png'];
    if (needed.every((name) => File('${folder.path}/$name').existsSync())) return;
    final draft = Directory('$root/.draft')..createSync(recursive: true);
    File('${draft.path}/$_drawn').createSync();
    for (final pose in Pose.values) {
      final image = await composeCharacter(look, pose, size: 512);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await File('${draft.path}/${pose.asset}.png').writeAsBytes(png!.buffer.asUint8List());
    }
    for (final old in Directory(root).listSync()) {
      if (old.path != draft.path) old.deleteSync(recursive: true);
    }
    draft.renameSync(folder.path); // all poses or none
  }

  Future<T?> _invoke<T>(String method, [Json? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null; // tests and platforms without a widget
    }
  }
}

final widgetBridgeProvider = Provider((ref) => const WidgetBridge());
