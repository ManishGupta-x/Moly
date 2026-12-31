import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/character_art.dart';
import '../../core/model/models.dart';
import '../../core/theme/app_theme.dart';

/// A person's character in one pose. Always described in words by whatever surrounds it.
class MolyCharacter extends ConsumerWidget {
  const MolyCharacter({required this.look, this.pose = Pose.neutral, super.key});

  final Look look;
  final Pose pose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(characterImageProvider((look, pose))).value;
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1,
        child: AnimatedSwitcher(
          duration: context.feedback * 2,
          // The next pose appears in front of the last one, which only goes then. Both half gone at the same time would
          // let the room shine through the person.
          switchInCurve: const Interval(0, 0.6, curve: Curves.easeOut),
          switchOutCurve: const Interval(0, 0.5),
          child: image == null
              ? const SizedBox.expand()
              : RawImage(
                  key: ValueKey((look, pose)),
                  image: image.clone(),
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
        ),
      ),
    );
  }
}

/// Round portrait for lists and confirmation.
class MolyAvatar extends StatelessWidget {
  const MolyAvatar({required this.look, this.size = 112, this.close = false, super.key});

  final Look look;
  final double size;

  /// Only the face, for where the picture is small.
  final bool close;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: ColoredBox(
      color: close ? context.moly.glow : context.colors.secondary,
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
