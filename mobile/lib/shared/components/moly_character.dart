import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/character_art.dart';
import '../../core/model/models.dart';
import '../../core/theme/app_theme.dart';
import 'liveliness.dart';

/// A person's character in one pose. Always described in words by whatever surrounds it.
class MolyCharacter extends ConsumerStatefulWidget {
  const MolyCharacter({required this.look, this.pose = Pose.neutral, this.beat, super.key});

  final Look look;
  final Pose pose;

  /// Lets it breathe and sway, for where it is large. Two that sit next to each other get different numbers from 0 to 1,
  /// so that they don't move as one. Null keeps it still.
  final double? beat;

  @override
  ConsumerState<MolyCharacter> createState() => _MolyCharacterState();
}

class _MolyCharacterState extends ConsumerState<MolyCharacter> with SingleTickerProviderStateMixin, Living {
  late final _life = Liveliness(widget.pose, beat: widget.beat ?? 0);

  @override
  void passes(double seconds) => _life.pass(seconds);

  @override
  bool get hurried => _life.springs;

  @override
  void didUpdateWidget(MolyCharacter old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose) {
      _life.pose = widget.pose;
      hurry();
    }
  }

  @override
  void dispose() {
    super.dispose(); // first the time, then what it moves
    _life.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = ref.watch(characterImageProvider((widget.look, widget.pose))).value;
    final alive = widget.beat != null && ref.watch(livelyProvider) && !MediaQuery.disableAnimationsOf(context);
    living = alive;
    final figure = AspectRatio(
      aspectRatio: 1,
      child: AnimatedSwitcher(
        duration: context.feedback * 2,
        // The next pose appears in front of the last one, which only goes then. Both half gone at the same time would
        // let the room shine through the person.
        switchInCurve: const Interval(0, 0.6, curve: Curves.easeOut),
        switchOutCurve: const Interval(0, 0.5),
        child: image == null
            ? const SizedBox.expand()
            : alive
            ? LivelyPicture(
                image,
                key: ValueKey((widget.look, widget.pose)),
                life: _life,
                details: Detail.of(widget.look, widget.pose),
              )
            : RawImage(
                key: ValueKey((widget.look, widget.pose)),
                image: image.clone(),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
      ),
    );
    return ExcludeSemantics(
      child: alive
          ? Listener(
              onPointerDown: (_) {
                _life.spring();
                hurry();
              },
              child: RepaintBoundary(child: figure),
            )
          : figure,
    );
  }
}

/// Round portrait for lists and confirmation.
class MolyAvatar extends StatelessWidget {
  const MolyAvatar({required this.look, this.size = 112, this.close = false, this.ground, super.key});

  final Look look;
  final double size;

  /// Only the face, for where the picture is small.
  final bool close;

  /// Behind the character. Otherwise the colour of a card.
  final Color? ground;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: ColoredBox(
      color: ground ?? (close ? context.moly.glow : context.colors.secondary),
      child: SizedBox.square(
        dimension: size,
        // The face sits in the upper middle of every pose.
        child: Transform.scale(
          scale: close ? 2.05 : 1.45,
          alignment: Alignment(0, close ? -0.62 : -0.5),
          child: MolyCharacter(look: look),
        ),
      ),
    ),
  );
}
