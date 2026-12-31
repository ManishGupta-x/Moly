import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';

/// One invite from waiting to mutual confirmation. The server's state decides what is shown.
class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({this.code, super.key});

  /// Only the person who just created the invite has this. It can't be fetched again.
  final String? code;

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  Invite? _invite;
  bool _closed = false;
  Timer? _poll;

  MolyController get _moly => ref.read(molyProvider.notifier);

  @override
  void initState() {
    super.initState();
    _check();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) => _check());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      final known = _invite;
      final invite = known == null ? await _moly.currentInvite() : await _moly.invite(known.id);
      if (mounted) _show(invite);
    } on ApiFailure {
      // Offline for a moment. The next check catches up.
    }
  }

  void _show(Invite? invite) {
    if (invite?.state == InviteState.paired) {
      _poll?.cancel();
      _moly.paired(); // the router moves on
    }
    setState(() {
      _invite = invite ?? _invite;
      _closed = invite == null || invite.state == InviteState.closed;
      if (_closed) _poll?.cancel();
    });
  }

  Future<void> _attempt(Future<void> Function(Invite invite) action) async {
    try {
      await action(_invite!);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      showNote(context, failureText(Strings.of(context), failure), kind: NoteKind.problem);
      unawaited(_check());
    }
  }

  Future<void> _close() => _attempt((invite) async {
    await _moly.closeInvite(invite.id);
    if (mounted) context.go('/pair');
  });

  @override
  Widget build(BuildContext context) => PageSteps(
    step: _closed ? 'closed' : (_invite == null, _invite?.partner == null),
    child: _step(Strings.of(context)),
  );

  Widget _step(Strings s) {
    final invite = _invite;
    if (_closed) {
      return MolyPage(
        title: s.inviteClosedTitle,
        canGoBack: false,
        actions: [MolyButton(s.inviteFresh, onPressed: () async => context.go('/pair'))],
        children: [
          Text(s.inviteClosedBody),
          const SizedBox(height: MolyTokens.spaceXl),
          const Center(child: MomentIcon('moly', size: 120)),
        ],
      );
    }
    if (invite == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return invite.partner == null ? _waiting(s) : _confirm(s, invite, invite.partner!);
  }

  Widget _waiting(Strings s) {
    final code = widget.code;
    return MolyPage(
      title: s.inviteTitle,
      canGoBack: false,
      actions: [
        if (code != null)
          MolyButton(
            s.inviteShare,
            onPressed: () => SharePlus.instance.share(ShareParams(text: s.inviteShareText(code))),
          ),
        MolyButton.soft(s.inviteCancel, onPressed: _close),
      ],
      children: [
        Text(s.inviteBody),
        const SizedBox(height: MolyTokens.spaceLg),
        if (code != null)
          Semantics(
            label: s.inviteCodeSpoken(code.split('').join(' ')),
            button: true,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => Clipboard.setData(ClipboardData(text: code)),
              child: MolyPanel(
                child: FittedBox(
                  child: Text(
                    '${code.substring(0, 4)} ${code.substring(4)}',
                    key: const ValueKey('code-shown'),
                    style: context.text.headlineMedium!.copyWith(fontSize: 40, height: 1.2, letterSpacing: 4),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: MolyTokens.spaceLg),
        Center(
          child: SizedBox(
            width: heroWidth(context) * 0.7,
            child: MolyCharacter(look: ref.watch(molyProvider).profile!.look, pose: Pose.missingYou, beat: 0),
          ),
        ),
        Text(s.inviteWaiting, textAlign: TextAlign.center),
      ],
    );
  }

  Widget _confirm(Strings s, Invite invite, Person partner) => MolyPage(
    title: s.confirmTitle(partner.nickname),
    canGoBack: false,
    actions: [
      if (invite.youConfirmed)
        MolyPanel(child: Text(s.confirmWaiting(partner.nickname), textAlign: TextAlign.center))
      else
        MolyButton(
          s.confirmYes,
          onPressed: () => _attempt((invite) async {
            final next = await _moly.confirmInvite(invite.id);
            if (mounted) _show(next);
          }),
        ),
      MolyButton.soft(s.confirmNo, onPressed: _close),
    ],
    children: [
      const SizedBox(height: MolyTokens.spaceMd),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: MolyTokens.spaceMd,
        children: [
          _Portrait(partner.look, partner.nickname),
          const MomentIcon('missing', size: 36),
          _Portrait(ref.watch(molyProvider).profile!.look, s.you),
        ],
      ),
      const SizedBox(height: MolyTokens.spaceLg),
      Text(s.confirmBody),
      const SizedBox(height: MolyTokens.spaceMd),
      _Promise(Icons.location_off_outlined, s.confirmNoLocation),
      const SizedBox(height: MolyTokens.spaceSm),
      _Promise(Icons.link_off_rounded, s.confirmAnytime),
    ],
  );
}

class _Portrait extends StatelessWidget {
  const _Portrait(this.look, this.name);

  final Look look;
  final String name;

  @override
  Widget build(BuildContext context) => Flexible(
    child: Column(
      spacing: MolyTokens.spaceSm,
      children: [
        MolyAvatar(look: look),
        Text(
          name,
          style: context.text.labelLarge,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

class _Promise extends StatelessWidget {
  const _Promise(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => MolyPanel(
    child: Row(
      spacing: MolyTokens.spaceMd,
      children: [
        Icon(icon, color: context.colors.primary),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
