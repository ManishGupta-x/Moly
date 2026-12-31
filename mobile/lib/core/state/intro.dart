import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the opening animation is still playing. The first page waits for it.
class Intro extends Notifier<bool> {
  Intro({this.plays = false});

  /// Only `main` lets it play. Someone who wants less motion goes straight on.
  final bool plays;

  @override
  bool build() => plays;

  void finish() => state = false;
}

final introProvider = NotifierProvider<Intro, bool>(Intro.new);
