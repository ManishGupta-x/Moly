/// Collecting Hearts by hand: the button for it, its sound, and the hearts that fly up.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/platform/sounds.dart';
import '../../core/state/appearance.dart';
import '../../core/state/hearts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import '../../shared/components/liveliness.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import 'hearts_parts.dart';

/// Brings what waits: today's visit, or an achievement that was reached. Nothing is booked before it is tapped, and
/// nothing is heard before the server said yes.
class CollectButton extends ConsumerStatefulWidget {
  const CollectButton.day({this.hearts, this.onCollected, this.number = true, super.key}) : achievement = null;

  const CollectButton.goal(Achievement this.achievement, {this.hearts, this.onCollected, super.key}) : number = true;

  /// Null for today's visit.
  final Achievement? achievement;

  /// What it brings. With it the button is as wide as it can be, and says so. Without it is small.
  final int? hearts;

  final ValueChanged<int>? onCollected;

  /// Whether how many there were flies up too. Not where it stands in the place of the button afterwards.
  final bool number;

  @override
  ConsumerState<CollectButton> createState() => _CollectButtonState();
}

class _CollectButtonState extends ConsumerState<CollectButton> with SingleTickerProviderStateMixin {
  late final _beat = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(appearanceProvider).sounds) unawaited(ref.read(soundsProvider).prepare());
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  Future<void> _collect() async {
    if (_busy) return;
    setState(() => _busy = true);
    // Once it is collected there is no button any more that it could start from.
    final party = Party.from(context, ref);
    final week = ref.read(heartsProvider)?.waiting?.day;
    try {
      final collector = ref.read(collectorProvider);
      final brought = await (widget.achievement == null ? collector.day() : collector.goal(widget.achievement!));
      if (brought > 0) {
        party.begin(
          brought,
          widget.achievement != null
              ? MolySound.achievement
              : week != null && week % 7 == 0
              ? MolySound.celebrate
              : MolySound.collect,
          number: widget.number,
        );
      }
      widget.onCollected?.call(brought);
    } on ApiFailure catch (failure) {
      if (mounted) showNote(context, failureText(Strings.of(context), failure), kind: NoteKind.problem, low: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    if (widget.hearts case final hearts?) {
      return MolyButton(
        s.collectHearts(hearts),
        icon: const Icon(Icons.favorite_rounded, size: 21),
        onPressed: _collect,
      );
    }
    final alive = ref.watch(livelyProvider) && !MediaQuery.disableAnimationsOf(context) && !_busy;
    if (alive && !_beat.isAnimating) _beat.repeat();
    if (!alive && _beat.isAnimating) _beat.reset();
    return AnimatedBuilder(
      animation: _beat,
      // Like a heart: twice, and a rest.
      builder: (context, child) {
        double knock(double when) => exp(-pow((_beat.value - when) / 0.05, 2)).toDouble();
        return Transform.scale(scale: 1 + 0.06 * (knock(0.12) + 0.6 * knock(0.28)), child: child);
      },
      child: FilledButton(
        style: FilledButton.styleFrom(
          textStyle: buttonFont(15),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          minimumSize: const Size(MolyTokens.minTapSize, 38),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        onPressed: _busy ? null : _collect,
        child: Text(s.collect, maxLines: 1),
      ),
    );
  }
}

/// A row that leads somewhere, with a button of its own at the end. Below it where the words are very large.
class CollectRow extends StatelessWidget {
  const CollectRow({required this.way, required this.button, super.key});

  final Widget way;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          way,
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(74, 0, MolyTokens.spaceMd, 12),
            child: Align(alignment: AlignmentDirectional.centerStart, child: button),
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: way),
        button,
        const SizedBox(width: MolyTokens.spaceMd),
      ],
    );
  }
}

/// A sound, a touch and a few hearts from where something was tapped. Everything that it needs is looked up before,
/// because what was tapped may be gone by then.
class Party {
  Party._(this._overlay, this._from, this._sounds, this._says, {required this.still});

  factory Party.from(BuildContext context, WidgetRef ref) {
    final box = context.findRenderObject();
    final screen = MediaQuery.sizeOf(context);
    final s = Strings.of(context);
    final (view, direction) = (View.of(context), Directionality.of(context));
    return Party._(
      Overlay.of(context, rootOverlay: true),
      box is RenderBox && box.hasSize ? box.localToGlobal(box.size.center(Offset.zero)) : screen.center(Offset.zero),
      ref.read(appearanceProvider).sounds ? ref.read(soundsProvider) : null,
      (hearts) => unawaited(SemanticsService.sendAnnouncement(view, s.heartsPlus(hearts), direction)),
      still: MediaQuery.disableAnimationsOf(context),
    );
  }

  final OverlayState _overlay;
  final Offset _from;
  final Sounds? _sounds;
  final void Function(int hearts) _says;
  final bool still;

  /// With [hearts] it also says how many there are. Everything but an ordinary day gets a bigger one.
  void begin(int? hearts, MolySound sound, {bool number = true}) {
    final big = sound != MolySound.collect;
    unawaited(_sounds?.play(sound));
    unawaited(big ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact());
    if (hearts != null) _says(hearts);
    if (still || !_overlay.mounted) return;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FlyingHearts(
        from: _from,
        hearts: number ? hearts : null,
        big: big,
        onDone: () {
          entry.remove();
          entry.dispose();
        },
      ),
    );
    _overlay.insert(entry);
  }
}

class _FlyingHearts extends StatefulWidget {
  const _FlyingHearts({required this.from, required this.hearts, required this.big, required this.onDone});

  final Offset from;
  final int? hearts;
  final bool big;
  final VoidCallback onDone;

  @override
  State<_FlyingHearts> createState() => _FlyingHeartsState();
}

class _FlyingHeartsState extends State<_FlyingHearts> with SingleTickerProviderStateMixin {
  late final _time =
      AnimationController(
          vsync: this,
          duration: Duration(milliseconds: widget.big ? 1900 : 1300),
        )
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onDone();
        })
        ..forward();

  late final _hearts = _scatter(Random(), widget.big ? 26 : 15);

  /// Upwards, like a small fountain. One after the other, so that they are not all in one place.
  static List<({double angle, double reach, double size, double turn, double at, int look})> _scatter(
    Random any,
    int count,
  ) => [
    for (var i = 0; i < count; i++)
      (
        angle: -pi / 2 + (i / (count - 1) - 0.5) * pi * 1.15 + (any.nextDouble() - 0.5) * 0.3,
        reach: 0.45 + 0.55 * any.nextDouble(),
        size: 13 + 17 * any.nextDouble(),
        turn: (any.nextDouble() - 0.5) * 1.4,
        at: 0.16 * any.nextDouble(),
        look: i % 3,
      ),
  ];

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final far = widget.big ? 250.0 : 165.0;
    final colors = [context.moly.heart, Color.lerp(context.moly.heart, Colors.white, 0.45)!];
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _time,
          builder: (context, _) => Stack(
            children: [
              for (final heart in _hearts)
                if (((_time.value - heart.at) / (1 - heart.at)).clamp(0.0, 1.0) case final way when way > 0)
                  Positioned(
                    left:
                        widget.from.dx +
                        cos(heart.angle) * far * heart.reach * Curves.easeOutCubic.transform(way) -
                        heart.size / 2,
                    top:
                        widget.from.dy +
                        sin(heart.angle) * far * heart.reach * Curves.easeOutCubic.transform(way) -
                        26 * way -
                        heart.size / 2,
                    child: Opacity(
                      opacity: 1 - Curves.easeIn.transform(((way - 0.45) / 0.55).clamp(0, 1)),
                      child: Transform.rotate(
                        angle: heart.turn * way,
                        child: Transform.scale(
                          scale: Curves.easeOutBack.transform(min(1, way * 5)),
                          child: heart.look == 0
                              ? HeartsPicture.gem(size: heart.size * 1.25)
                              : VividIcon(Icons.favorite_rounded, size: heart.size, color: colors[heart.look - 1]),
                        ),
                      ),
                    ),
                  ),
              if (widget.hearts case final hearts?)
                Positioned(
                  left: widget.from.dx - 90,
                  width: 180,
                  top: widget.from.dy - 46 - 54 * Curves.easeOutCubic.transform(_time.value),
                  child: Opacity(
                    opacity: min(1, _time.value * 8) * (1 - Curves.easeIn.transform(max(0, _time.value * 2 - 1))),
                    child: Text(
                      heartsText(hearts, signed: true),
                      textAlign: TextAlign.center,
                      style: buttonFont(30).copyWith(
                        color: context.colors.primary,
                        decoration: TextDecoration.none,
                        shadows: [Shadow(color: context.colors.secondary, blurRadius: 10)],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
