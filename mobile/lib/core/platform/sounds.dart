import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Made by design-system/scripts/make_sounds.py. Native code looks for `assets/sounds/<name>.wav`.
enum MolySound {
  /// Today's Hearts are collected.
  collect,

  /// A whole week, or something unlocked.
  celebrate,

  /// An achievement is collected.
  achievement,
}

/// Plays Moly's own short sounds. They mix with music, and a phone that is silent stays silent.
class Sounds {
  const Sounds();

  static const _channel = MethodChannel('moly/sound');

  /// Reads them already, so that none comes late.
  Future<void> prepare() async {
    for (final sound in MolySound.values) {
      await _ask('load', sound);
    }
  }

  Future<void> play(MolySound sound) => _ask('play', sound);

  Future<void> _ask(String what, MolySound sound) async {
    try {
      await _channel.invokeMethod<void>(what, {'name': sound.name});
    } on PlatformException {
      // Nobody misses a sound so much that it is worth a message.
    } on MissingPluginException {
      // A platform without one.
    }
  }
}

final soundsProvider = Provider((_) => const Sounds());
