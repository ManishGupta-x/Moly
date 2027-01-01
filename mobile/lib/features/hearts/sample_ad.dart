import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';

/// Stands in for an ad. True when it was watched to its end. It can be closed at any time, like a real one.
Future<bool> showSampleAd(BuildContext context) async =>
    await showGeneralDialog<bool>(
      context: context,
      barrierColor: Colors.transparent,
      transitionDuration: context.feedback * 2,
      transitionBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      pageBuilder: (_, _, _) => const SampleAd(),
    ) ??
    false;

class SampleAd extends StatefulWidget {
  const SampleAd({super.key});

  static const long = Duration(seconds: 5);

  @override
  State<SampleAd> createState() => _SampleAdState();
}

class _SampleAdState extends State<SampleAd> with SingleTickerProviderStateMixin {
  // Runs at its own pace for everybody: it is a wait and no decoration.
  late final _time =
      AnimationController(vsync: this, duration: SampleAd.long, animationBehavior: AnimationBehavior.preserve)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) Navigator.pop(context, true);
        })
        ..forward();

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return AnnotatedRegion(
      value: phoneEdges(dark: true),
      child: Material(
        color: const Color(0xFF2A1620),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: MolyTokens.spaceGutter,
                  children: [
                    SizedBox.square(
                      dimension: 96,
                      child: AnimatedBuilder(
                        animation: _time,
                        builder: (context, _) => Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: 1 - _time.value,
                              strokeWidth: 6,
                              strokeCap: StrokeCap.round,
                              color: Colors.white,
                              backgroundColor: Colors.white24,
                            ),
                            Center(
                              child: Text(
                                '${(SampleAd.long.inSeconds * (1 - _time.value)).ceil()}',
                                textScaler: TextScaler.noScaling,
                                style: context.text.headlineMedium!.copyWith(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(s.adSample, style: context.text.titleMedium!.copyWith(color: Colors.white)),
                  ],
                ),
              ),
              PositionedDirectional(
                top: MolyTokens.spaceSm,
                end: MolyTokens.spaceMd,
                child: RoundButton(
                  Icons.close_rounded,
                  key: const ValueKey('close-ad'),
                  tooltip: s.adClose,
                  onPressed: () => Navigator.pop(context, false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
