import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/widget_bridge.dart';

/// What the phone's own question was answered with.
enum PhoneAnswer { ask, yes, no }

/// Notifications on this phone. They belong to the phone, not to the account.
@immutable
class Notices {
  const Notices({this.answer = PhoneAnswer.ask, this.on = false, this.detail = false});

  Notices.fromJson(Map<dynamic, dynamic> json)
    : answer = PhoneAnswer.values.asNameMap()[json['allowed']] ?? PhoneAnswer.ask,
      on = json['on'] as bool? ?? false,
      detail = json['detail'] as bool? ?? false;

  final PhoneAnswer answer;

  /// What was chosen in Moly.
  final bool on;

  /// They say what it is, and who sent it. Otherwise only that there is something.
  final bool detail;

  /// Both Moly and the phone agree.
  bool get active => on && answer == PhoneAnswer.yes;

  /// Somebody wants them, and only the phone's settings stand in the way.
  bool get blocked => answer == PhoneAnswer.no;
}

/// Null where there are none: on an Android phone without Google, and until the phone has answered.
class NoticesControl extends Notifier<Notices?> {
  @override
  Notices? build() {
    // The answer can change in the phone's settings while Moly waits in the background.
    final lifecycle = AppLifecycleListener(onResume: _look);
    ref.onDispose(lifecycle.dispose);
    _look();
    return null;
  }

  Future<void> _look() async => _keep(await ref.read(widgetBridgeProvider).notices);

  void _keep(Map<dynamic, dynamic>? json) {
    if (ref.mounted) state = json == null ? null : Notices.fromJson(json);
  }

  /// Switching them on for the first time brings up the phone's own question. Once that was answered with no, only the
  /// phone's settings help, so they open.
  Future<void> change({bool? on, bool? detail}) async {
    final now = state;
    if (now == null) return;
    final bridge = ref.read(widgetBridgeProvider);
    _keep(await bridge.setNotices(on: on ?? now.on, detail: detail ?? now.detail));
    // An Android phone may have asked once more.
    if (on == true && now.blocked && (state?.blocked ?? false)) await bridge.openNoticeSettings();
  }
}

final noticesProvider = NotifierProvider<NoticesControl, Notices?>(NoticesControl.new);
