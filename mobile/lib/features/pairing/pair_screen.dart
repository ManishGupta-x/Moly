import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/keep_look.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';

/// Create an invite, or enter the code from one.
class PairScreen extends ConsumerStatefulWidget {
  const PairScreen({super.key});

  @override
  ConsumerState<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends ConsumerState<PairScreen> {
  final _code = TextEditingController();
  bool _entering = false;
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

  Future<void> _join() async {
    setState(() => _error = null);
    try {
      await _moly.claimInvite(_code.text);
      if (mounted) context.go('/invite');
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failureText(Strings.of(context), failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const MolyTopBar(canGoBack: false, showSettings: true),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceGutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: MolyTokens.spaceMd,
                  children: [
                    Semantics(header: true, child: Text(s.pairTitle, style: context.text.headlineMedium)),
                    Text(s.pairBody),
                    const KeepLook(),
                    if (state.disconnectPending) MolyPanel(child: Text(s.disconnectPending)),
                    if (state.profile != null)
                      Center(
                        child: SizedBox(
                          width: heroWidth(context) * 0.8,
                          child: MolyCharacter(look: state.profile!.look, beat: 0),
                        ),
                      ),
                    if (_entering) ...[
                      TextField(
                        key: const ValueKey('invite-code'),
                        controller: _code,
                        autofocus: true,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.characters,
                        textAlign: TextAlign.center,
                        style: context.text.headlineMedium,
                        inputFormatters: [LengthLimitingTextInputFormatter(12)],
                        onSubmitted: (_) => _join(),
                        decoration: InputDecoration(labelText: s.pairCodeLabel, errorText: _error),
                      ),
                      MolyButton(s.pairCodeJoin, onPressed: _join),
                      MolyButton.soft(s.cancel, onPressed: () async => setState(() => _entering = false)),
                    ] else ...[
                      MolyButton(s.pairCreate, onPressed: _create),
                      MolyButton.soft(s.pairHaveCode, onPressed: () async => setState(() => _entering = true)),
                      // Not while an ended pairing still has to reach the server.
                      if (state.profile != null && !state.disconnectPending)
                        MolyButton(
                          s.explore,
                          icon: const MomentIcon('awake', size: 26),
                          onPressed: () async => _moly.explore(),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
