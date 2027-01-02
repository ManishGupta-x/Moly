import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/theme/vivid.dart';
import 'moly_character.dart';

/// What a notification will look like on an iPhone, with or without the partner.
class NoticeCard extends StatelessWidget {
  const NoticeCard({required this.partner, required this.detail, super.key});

  final Person partner;
  final bool detail;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final dark = context.moly.palette.dark;
    return Semantics(
      label: '${detail ? partner.nickname : s.appName}. ${detail ? s.sayMissingYou : s.noticeNews}',
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3, // a picture of one
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360, minHeight: 68),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: dark ? Color.lerp(context.colors.secondary, Colors.white, 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: context.colors.primary.withValues(alpha: dark ? 0 : 0.14),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: context.feedback * 2,
            layoutBuilder: (now, before) =>
                Stack(alignment: AlignmentDirectional.centerStart, children: [...before, ?now]),
            child: Row(
              key: ValueKey(detail),
              spacing: 11,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9.5),
                  child: Image.asset('assets/images/app_icon.png', width: 40, height: 40),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail ? partner.nickname : s.appName,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: context.text.labelMedium!.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(detail ? s.sayMissingYou : s.noticeNews, style: context.text.bodySmall),
                    ],
                  ),
                ),
                if (detail)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9.5),
                    child: ColoredBox(
                      color: const Vivid(0xFFFFC8DD),
                      child: SizedBox.square(
                        dimension: 44,
                        // Head and shoulders, like Notice.swift draws them.
                        child: OverflowBox(
                          maxWidth: 63,
                          maxHeight: 63,
                          alignment: const Alignment(0, -0.92),
                          child: MolyCharacter(look: partner.look, pose: Pose.missingYou),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The card on a soft ground, as it lies on a phone's first screen.
class NoticeStage extends StatelessWidget {
  const NoticeStage({required this.partner, required this.detail, super.key});

  final Person partner;
  final bool detail;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(MolyTokens.radiusPanel - 6),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [context.moly.glow, Color.lerp(context.moly.glow, context.colors.primary, 0.28)!],
      ),
    ),
    child: NoticeCard(partner: partner, detail: detail),
  );
}
