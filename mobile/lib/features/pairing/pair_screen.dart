import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/code_field.dart';
import '../../shared/components/keep_look.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';
import '../auth/code_boxes.dart';
import 'two_places.dart';

/// Create an invite, or enter the code from one.
class PairScreen extends ConsumerStatefulWidget {
  const PairScreen({super.key});

  @override
  ConsumerState<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends ConsumerState<PairScreen> {
  final _code = TextEditingController();
  bool _entering = false;
  bool _joining = false;
  String? _error;

  MolyController get _moly => ref.read(molyProvider.notifier);

  @override
  void initState() {
    super.initState();
    _resume();
  }

  /// Someone who closed the app in the middle of confirming continues where they were.
  Future<void> _resume() async {
    try {
      final invite = await _moly.currentInvite();
      if (invite?.partner != null && mounted) context.go('/invite');
    } on ApiFailure {
      // Nothing to resume. The buttons report problems themselves.
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    try {
      final invite = await _moly.createInvite();
      if (mounted) context.go('/invite?code=${invite['code']}');
    } on ApiFailure catch (failure) {
      if (mounted) showNote(context, failureText(Strings.of(context), failure), kind: NoteKind.problem);
    }
  }

  /// With the eighth letter, or with the button after something went wrong.
  Future<void> _join() async {
    if (_joining || _code.text.length < InviteCode.length) return;
    _joining = true;
    setState(() => _error = null);
    try {
      await _moly.claimInvite(_code.text);
      if (mounted) context.go('/invite');
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failureText(Strings.of(context), failure));
    } finally {
      _joining = false;
    }
  }

  void _enter(bool entering) => setState(() {
    _entering = entering;
    _error = null;
    _code.clear();
  });

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    return PopScope(
      canPop: !_entering,
      onPopInvokedWithResult: (popped, _) => popped ? null : _enter(false),
      child: PageSteps(step: _entering, child: _entering ? _enterCode(s, state) : _choose(s, state)),
    );
  }

  Widget _choose(Strings s, MolyState state) => MolyPage(
    canGoBack: false,
    showSettings: true,
    actions: [
      MolyButton(s.pairCreate, onPressed: _create),
      MolyButton.soft(s.pairHaveCode, onPressed: () async => _enter(true)),
      // Not while an ended pairing still has to reach the server.
      if (state.profile != null && !state.disconnectPending)
        TextButton(onPressed: _moly.explore, child: Text(s.explore)),
    ],
    children: [
      const SizedBox(height: MolyTokens.spaceXl),
      if (state.profile case final me?) TwoPlaces(mine: me.look),
      const SizedBox(height: MolyTokens.spaceXl),
      PairTitle(s.pairTitle, body: s.pairBody),
      const SizedBox(height: MolyTokens.spaceMd),
      const KeepLook(),
      if (state.disconnectPending) MolyPanel(child: Text(s.disconnectPending)),
    ],
  );

  Widget _enterCode(Strings s, MolyState state) {
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return MolyPage(
      onBack: () => _enter(false),
      children: [
        SizedBox(height: typing ? MolyTokens.spaceXs : MolyTokens.spaceXl),
        if (state.profile case final me?) TwoPlaces(mine: me.look, small: typing),
        SizedBox(height: typing ? MolyTokens.spaceMd : MolyTokens.spaceXl),
        PairTitle(s.pairCodeTitle),
        const SizedBox(height: MolyTokens.spaceLg),
        CodeBoxes.invite(
          key: const ValueKey('invite-code'),
          controller: _code,
          label: s.pairCodeLabel,
          error: _error,
          onChanged: (code) {
            if (code.length == InviteCode.length) {
              unawaited(_join());
            } else if (_error != null) {
              setState(() => _error = null);
            }
          },
        ),
        const SizedBox(height: MolyTokens.spaceLg),
        ValueListenableBuilder(
          valueListenable: _code,
          builder: (context, code, _) =>
              MolyButton(s.pairCodeJoin, onPressed: code.text.length < InviteCode.length ? null : _join),
        ),
      ],
    );
  }
}
