import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/guide.dart';
import '../../core/state/moly_controller.dart';
import '../../core/state/notices.dart';
import '../../core/storage/vault.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/notice_card.dart';
import '../hearts/daily_greeting.dart';

/// Asks once whether Moly may show notifications, when somebody who is paired is on Home. The phone asks its own question
/// only after a yes, because it never does so a second time. Whoever says no finds the switch in the settings.
class NoticeAsk extends ConsumerStatefulWidget {
  const NoticeAsk({required this.atHome, required this.child, super.key});

  final bool atHome;
  final Widget child;

  @override
  ConsumerState<NoticeAsk> createState() => _NoticeAskState();
}

class _NoticeAskState extends ConsumerState<NoticeAsk> {
  Timer? _soon;

  @override
  void dispose() {
    _soon?.cancel();
    super.dispose();
  }

  bool _due() =>
      widget.atHome &&
      (ModalRoute.isCurrentOf(context) ?? true) &&
      ref.read(noticesProvider)?.answer == PhoneAnswer.ask &&
      ref.read(molyProvider).phase == Phase.paired &&
      ref.read(molyProvider).pair != null &&
      !ref.read(guideProvider);

  Future<void> _ask() async {
    final vault = ref.read(vaultProvider);
    if (await vault.askedForNotices || !mounted || !_due()) return;
    await vault.saveAskedForNotices();
    if (mounted) await showFade<void>(context, (_) => _Question(ref.read(molyProvider).pair!.partner));
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(greetsProvider)) {
      ref
        ..watch(noticesProvider)
        ..watch(guideProvider)
        ..watch(molyProvider.select((moly) => (moly.phase, moly.pair == null)));
      _soon?.cancel();
      // After the greeting of the day, should there be one. What covers Home makes this wait.
      if (_due()) _soon = Timer(const Duration(milliseconds: 1600), () => unawaited(_ask()));
    }
    return widget.child;
  }
}

class _Question extends ConsumerWidget {
  const _Question(this.partner);

  final Person partner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(MolyTokens.spaceGutter),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Arrives(child: NoticeStage(partner: partner, detail: false)),
              const SizedBox(height: MolyTokens.spaceGutter),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MolyTokens.spaceGutter,
                ), // two lines of about one length
                child: Semantics(
                  header: true,
                  child: Text(
                    s.noticesAsk(partner.nickname),
                    textAlign: TextAlign.center,
                    style: context.text.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: MolyTokens.spaceGutter),
              MolyButton(
                s.noticesYes,
                key: const ValueKey('notices-yes'),
                icon: const Icon(Icons.notifications_rounded, size: 21),
                onPressed: () async {
                  await ref.read(noticesProvider.notifier).change(on: true);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              TextButton(
                key: const ValueKey('notices-no'),
                onPressed: () => Navigator.pop(context),
                child: Text(s.noticesNo),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Comes in from above and a little too large, like a notification does.
class _Arrives extends StatelessWidget {
  const _Arrives({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 620),
    curve: Curves.easeOutBack,
    builder: (context, here, child) => Opacity(
      opacity: here.clamp(0, 1),
      child: Transform.scale(scale: 0.86 + 0.14 * here, child: child),
    ),
    child: child,
  );
}
