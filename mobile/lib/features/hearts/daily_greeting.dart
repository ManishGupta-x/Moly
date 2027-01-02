import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/state/appearance.dart';
import '../../core/state/hearts.dart';
import '../../core/state/moly_controller.dart';
import '../../core/storage/vault.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'collecting.dart';
import 'hearts_parts.dart';
import 'streak_screen.dart';

/// Whether something may come up by itself, like the streak or a question. Only `main` switches it on.
final greetsProvider = Provider((_) => false);

/// Shows the streak once a day, when somebody is on Home and today still waits to be collected. Whoever closes it, or
/// hides the streak in the settings, still finds the day on the pages about Hearts.
class DailyGreeting extends ConsumerStatefulWidget {
  const DailyGreeting({required this.atHome, required this.child, super.key});

  final bool atHome;
  final Widget child;

  @override
  ConsumerState<DailyGreeting> createState() => _DailyGreetingState();
}

class _DailyGreetingState extends ConsumerState<DailyGreeting> {
  Timer? _soon;

  @override
  void dispose() {
    _soon?.cancel();
    super.dispose();
  }

  /// Which greeting would be due, if any. Another person on this phone gets their own.
  String? _due() {
    final waiting = ref.read(heartsProvider)?.waiting;
    if (waiting == null || !widget.atHome || !(ModalRoute.isCurrentOf(context) ?? true)) return null;
    if (ref.read(heartsOfflineProvider) || !ref.read(appearanceProvider).streak) return null;
    final now = DateTime.now();
    return '${ref.read(molyProvider).profile?.id}/${now.year}-${now.month}-${now.day}/${waiting.day}';
  }

  Future<void> _greet() async {
    final vault = ref.read(vaultProvider);
    final greeted = await vault.greeted;
    if (!mounted) return;
    final due = _due();
    if (due == null || due == greeted) return;
    await vault.saveGreeted(due);
    if (mounted && _due() == due) await showDaily(context, ref.read(heartsProvider)!);
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(greetsProvider)) {
      ref
        ..watch(heartsProvider.select((hearts) => hearts?.waiting?.day))
        ..watch(heartsOfflineProvider)
        ..watch(appearanceProvider.select((look) => look.streak));
      _soon?.cancel();
      // Home comes first. Whoever goes on at once isn't held up.
      if (_due() != null) _soon = Timer(const Duration(milliseconds: 900), () => unawaited(_greet()));
    }
    return widget.child;
  }
}

Future<void> showDaily(BuildContext context, Hearts hearts) =>
    showFade<void>(context, (_) => _Daily(hearts.waiting!, returns: hearts.best > 0, weekly: hearts.weekly));

class _Daily extends StatefulWidget {
  const _Daily(this.waiting, {required this.returns, required this.weekly});

  /// As it was when this opened. Once it is collected nothing waits any more.
  final Waiting waiting;

  /// This person has had a streak before.
  final bool returns;
  final int weekly;

  @override
  State<_Daily> createState() => _DailyState();
}

class _DailyState extends State<_Daily> {
  int? _brought;
  Timer? _close;

  @override
  void dispose() {
    _close?.cancel();
    super.dispose();
  }

  void _collected(int brought) {
    if (!mounted) return;
    if (brought <= 0) return Navigator.pop(context); // it was collected on another phone
    setState(() => _brought = brought);
    // It has said everything. A screen reader needs longer.
    if (MediaQuery.accessibleNavigationOf(context)) return;
    _close = Timer(const Duration(milliseconds: 2100), () {
      if (mounted && (ModalRoute.isCurrentOf(context) ?? false)) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final day = widget.waiting.day;
    final ofWeek = (day - 1) % 7 + 1;
    final brought = _brought;
    return Dialog(
      insetPadding: const EdgeInsets.all(MolyTokens.spaceGutter),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, MolyTokens.spaceGutter, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: PopsWith(
                      value: brought ?? 0,
                      child: Treasure(
                        ofWeek == 7 ? 'assets/hearts/gift.webp' : 'assets/hearts/flame.webp',
                        size: min(132, MediaQuery.sizeOf(context).height * 0.2),
                      ),
                    ),
                  ),
                  const SizedBox(height: MolyTokens.spaceSm),
                  Semantics(
                    header: true,
                    child: Text(
                      day == 1 && widget.returns ? s.streakBack : s.streakInARow(day),
                      textAlign: TextAlign.center,
                      style: context.text.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    streakHope(s, ofWeek, widget.weekly),
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: MolyTokens.spaceGutter),
                  WeekTrack(ofWeek, open: brought == null),
                  const SizedBox(height: MolyTokens.spaceGutter),
                  AnimatedSwitcher(
                    duration: context.feedback,
                    layoutBuilder: (now, before) =>
                        Stack(fit: StackFit.passthrough, alignment: Alignment.center, children: [...before, ?now]),
                    child: brought == null
                        ? CollectButton.day(
                            key: const ValueKey('daily-collect'),
                            hearts: widget.waiting.hearts,
                            onCollected: _collected,
                            number: false,
                          )
                        : ConstrainedBox(
                            key: const ValueKey('daily-done'),
                            constraints: const BoxConstraints(minHeight: 52),
                            child: Center(
                              heightFactor: 1,
                              child: HeartCount(brought, size: 27, signed: true, color: context.colors.primary),
                            ),
                          ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: IconButton(
                key: const ValueKey('daily-close'),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close_rounded, size: 22),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
