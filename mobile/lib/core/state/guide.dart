import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/vault.dart';
import 'moly_controller.dart';

/// Whether the short guide is still to come. It opens once, when someone who is new on this phone reaches home.
class Guide extends Notifier<bool> {
  Guide([this.stored]);

  /// What the phone remembers. Null while nobody new was here: whoever used Moly before there was a guide knows it.
  final bool? stored;

  late bool _known = stored != null;

  @override
  bool build() {
    // Everybody new begins signed out.
    ref.listen(molyProvider.select((state) => state.phase), (_, phase) {
      if (phase == Phase.signedOut && !_known) _keep(true);
    });
    return stored ?? false;
  }

  /// Read or skipped. From now on it only opens when asked for.
  void finish() => _keep(false);

  void _keep(bool due) {
    _known = true;
    state = due;
    unawaited(ref.read(vaultProvider).saveGuideDue(due));
  }
}

final guideProvider = NotifierProvider<Guide, bool>(Guide.new);
