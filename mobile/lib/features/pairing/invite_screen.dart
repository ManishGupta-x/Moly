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
import '../../shared/components/live_time.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import '../auth/code_boxes.dart';
import 'two_places.dart';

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

  Look get _mine => ref.watch(molyProvider).profile!.look;

  Widget _waiting(Strings s) {
    final code = widget.code;
    return MolyPage(
      canGoBack: false,
      actions: [
        if (code != null)
          MolyButton(
            s.inviteShare,
            icon: const Icon(Icons.ios_share_rounded, size: 20),
            onPressed: () => SharePlus.instance.share(ShareParams(text: s.inviteShareText(code))),
          ),
        TextButton(onPressed: _close, child: Text(s.inviteCancel)),
      ],
      children: [
        const SizedBox(height: MolyTokens.spaceXl),
        Semantics(
          label: s.inviteWaiting,
          excludeSemantics: true,
          child: TwoPlaces(mine: _mine, waiting: true),
        ),
        const SizedBox(height: MolyTokens.spaceXl),
        PairTitle(s.inviteTitle, body: code == null ? s.inviteWaiting : s.inviteBody),
        const SizedBox(height: MolyTokens.spaceLg),
        if (code != null) _Code(code, ends: _invite!.expiresAt),
      ],
    );
  }

  Widget _confirm(Strings s, Invite invite, Person partner) => MolyPage(
    canGoBack: false,
    actions: [
      if (invite.youConfirmed)
        MolyPanel(child: Text(s.confirmWaiting(partner.nickname), textAlign: TextAlign.center))
      else
        MolyButton(
          s.confirmYes,
          icon: const Icon(Icons.favorite_rounded, size: 20),
          onPressed: () => _attempt((invite) async {
            final next = await _moly.confirmInvite(invite.id);
            if (mounted) _show(next);
          }),
        ),
      MolyButton.soft(s.confirmNo, onPressed: _close),
    ],
    children: [
      const SizedBox(height: MolyTokens.spaceXl),
      TwoPlaces(mine: _mine, partner: partner, waiting: true, agreed: invite.youConfirmed),
      const SizedBox(height: MolyTokens.spaceLg),
      PairTitle(s.confirmTitle(partner.nickname)),
      const SizedBox(height: MolyTokens.spaceSm),
      // What the yes is about. It stays readable, also for someone in a hurry.
      Text(s.confirmBody, textAlign: TextAlign.center, style: context.text.bodySmall),
      const SizedBox(height: MolyTokens.spaceLg),
      _Promises({Icons.location_off_rounded: s.confirmNoLocation, Icons.link_off_rounded: s.confirmAnytime}),
    ],
  );
}

/// The code in large letters, how long it still works, and a way to copy it.
class _Code extends StatefulWidget {
  const _Code(this.code, {required this.ends});

  final String code;
  final DateTime ends;

  @override
  State<_Code> createState() => _CodeState();
}

class _CodeState extends State<_Code> {
  /// Runs while the button says that it is done. A message would cover the button that shares.
  Timer? _copied;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    _copied?.cancel();
    setState(() => _copied = Timer(const Duration(seconds: 2), () => setState(() => _copied = null)));
  }

  @override
  void dispose() {
    _copied?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final (code, done) = (widget.code, _copied != null);
    return Column(
      children: [
        Semantics(
          label: s.inviteCodeSpoken(code.split('').join(' ')),
          excludeSemantics: true,
          child: GestureDetector(
            onTap: _copy,
            child: CodeRow(code, key: const ValueKey('code-shown'), invite: true),
          ),
        ),
        const SizedBox(height: MolyTokens.spaceXs),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MolyTokens.spaceSm,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Icon(Icons.schedule_rounded, size: 17, color: context.colors.onSurface.withValues(alpha: 0.7)),
                LiveLabel.left(widget.ends, style: context.text.bodySmall),
              ],
            ),
            TextButton.icon(
              key: const ValueKey('copy'),
              onPressed: _copy,
              icon: AnimatedSwitcher(
                duration: context.feedback,
                transitionBuilder: (sign, scale) => ScaleTransition(scale: scale, child: sign),
                child: Icon(done ? Icons.check_rounded : Icons.copy_rounded, key: ValueKey(done), size: 17),
              ),
              label: Semantics(liveRegion: done, child: Text(done ? s.copied : s.copy)),
            ),
          ],
        ),
      ],
    );
  }
}

/// What Moly never does, side by side. Below each other where letters are large.
class _Promises extends StatelessWidget {
  const _Promises(this.all);

  final Map<IconData, String> all;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final cards = [
      for (final MapEntry(key: sign, value: text) in all.entries)
        MolyPanel(
          padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceSm, vertical: MolyTokens.spaceMd),
          child: Column(
            spacing: MolyTokens.spaceSm,
            children: [
              Icon(sign, color: context.colors.primary),
              Text(text, textAlign: TextAlign.center, style: context.text.labelMedium),
            ],
          ),
        ),
    ];
    return large
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: MolyTokens.spaceSm, children: cards)
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [for (final card in cards) Expanded(child: card)],
            ),
          );
  }
}
