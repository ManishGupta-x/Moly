import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'catalog.g.dart';
import 'model/models.dart';

/// The shared list of character choices and their colours (contracts/character-manifest.json).
class CharacterManifest {
  CharacterManifest.fromJson(Json json)
    : options = (json['options'] as Json).map((k, v) => MapEntry(k, (v as List<dynamic>).cast<String>())),
      defaults = Look.fromJson(json['defaults'] as Json),
      _tints = json['tints'] as Json;

  final Map<String, List<String>> options;
  final Look defaults;
  final Json _tints;

  /// The colour of a choice, or null for choices that aren't colours (such as `base`).
  ui.Color? tint(String option, String? choice) {
    final hex = (_tints[option] as Json?)?[choice] as String?;
    return hex == null ? null : ui.Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
  }

  static final Future<CharacterManifest> instance = rootBundle
      .loadString('assets/characters/manifest.json')
      .then((text) => CharacterManifest.fromJson(jsonDecode(text) as Json));
}

final manifestProvider = FutureProvider((ref) => CharacterManifest.instance);

/// The colours each finished picture was painted in. Those need no tinting.
const _painted = {
  'bun': {'skin': 'peach', 'hairColor': 'espresso', 'outfitColor': 'pink'},
  'kit': {'skin': 'peach', 'hairColor': 'espresso', 'outfitColor': 'charcoal'},
  // Avatars bring their own clothes.
  'bunny': {'skin': 'peach', 'hairColor': 'espresso'},
  'cocoa': {'skin': 'peach', 'hairColor': 'espresso'},
};

/// Size of a 512 pixel fabric tile on a 640 pixel character.
const _fabricScale = 0.3;

/// Draws one pose of a character. Used for the app and for the pictures handed to the home-screen widget.
///
/// The artwork is a finished picture plus grey layers cut from it (skin, hair, outfit). Multiplying a layer by the
/// chosen colour recolours exactly those pixels. See build_art.py and cut_avatars.py in design-system/scripts.
Future<ui.Image> composeCharacter(Look look, Pose pose, {int size = 640}) async {
  final manifest = await CharacterManifest.instance;
  // Artwork a newer app knows and this one doesn't falls back to what it has: the character below an avatar, or the first one.
  final base = [
    look.avatar,
    look.choices['base'],
    manifest.defaults.choices['base'],
  ].nonNulls.firstWhere(_painted.containsKey);
  final folder = 'assets/characters/$base/${pose.asset}';

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final target = ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
  Future<ui.Image> load(String asset) async {
    final codec = await ui.instantiateImageCodecFromBuffer(await rootBundle.loadBuffer(asset));
    return (await codec.getNextFrame()).image;
  }

  Future<void> draw(String asset, [ui.Color? tint]) async {
    final image = await load(asset);
    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      target,
      ui.Paint()
        ..filterQuality = ui.FilterQuality.medium
        ..colorFilter = tint == null ? null : ui.ColorFilter.mode(tint, ui.BlendMode.modulate),
    );
    image.dispose();
  }

  await draw('$folder.webp');
  for (final MapEntry(key: part, value: original) in _painted[base]!.entries) {
    final tint = manifest.tint(part, look.choices[part]);
    if (tint != null && look.choices[part] != original) await draw('${folder}_$part.webp', tint);
  }
  final outfit = look.choices['outfitColor'];
  if (Catalog.outfits.containsKey(outfit) && _painted[base]!.containsKey('outfitColor')) {
    // The same grey layer, multiplied by a fabric instead of a colour.
    final fabric = await load('assets/images/pattern_$outfit.webp');
    final scale = size / 640 * _fabricScale;
    final shader = ui.ImageShader(
      fabric,
      ui.TileMode.repeated,
      ui.TileMode.repeated,
      Float64List.fromList([scale, 0, 0, 0, 0, scale, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]),
      filterQuality: ui.FilterQuality.medium,
    );
    canvas.saveLayer(target, ui.Paint());
    await draw('${folder}_outfitColor.webp');
    canvas
      ..drawRect(
        target,
        ui.Paint()
          ..shader = shader
          ..blendMode = ui.BlendMode.modulate,
      )
      ..restore();
    fabric.dispose();
  }
  return recorder.endRecording().toImage(size, size);
}

/// Kept while something shows it, and a little longer so switching back and forth doesn't flicker.
final characterImageProvider = FutureProvider.autoDispose.family<ui.Image, (Look, Pose)>((ref, request) async {
  final image = await composeCharacter(request.$1, request.$2);
  ref.onDispose(image.dispose);
  return image;
});
