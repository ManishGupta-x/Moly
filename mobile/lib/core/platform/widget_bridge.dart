import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../character_art.dart';
import '../model/models.dart';
import '../network/api_client.dart';

enum WidgetSize { small, medium }

/// Talks to the native home-screen widget. Native code keeps working while Flutter isn't running, so it gets
/// its own display snapshot, its own read-only token and finished pictures of the partner.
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
        'partner': pair.raw['partner'],
      }),
    });
  });

  Future<void> saveToken(String token) =>
      _inOrder(() => _invoke<void>('saveToken', {'token': token, 'baseUrl': apiBaseUrl}));

  /// Removes the partner from every widget and ends its background access.
  Future<void> clear() => _inOrder(() => _invoke<void>('clear'));

  Future<bool> get hidden async => await _invoke<bool>('isHidden') ?? false;
  Future<void> setHidden(bool hidden) => _invoke('setHidden', {'hidden': hidden});

  /// Android can offer to place the widget. False where that isn't possible (iOS, some launchers).
  Future<bool> offerToPlace(WidgetSize size) async => await _invoke<bool>('place', {'size': size.name}) ?? false;

  /// The widget only ever shows ready-made pictures: one PNG per pose for the partner's current look.
  Future<void> _drawPartner(Look look) async {
    final root = await _invoke<String>('artDirectory');
    if (root == null) return;
    final folder = Directory('$root/${look.key}');
    if (folder.existsSync()) return;
    final draft = Directory('$root/.draft')..createSync(recursive: true);
    for (final pose in Pose.values) {
      final image = await composeCharacter(look, pose, size: 400);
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
