import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/notices.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/notice_card.dart';

/// Whether this phone shows notifications, and how much they say. Nothing where there are none.
class NoticeSettings extends ConsumerWidget {
  const NoticeSettings(this.partner, {super.key});

  final Person partner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesProvider);
    if (notices == null) return const SizedBox.shrink();
    final s = Strings.of(context);
    final control = ref.read(noticesProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MolyHeading(s.notices),
        AnimatedOpacity(
          opacity: notices.active ? 1 : 0.5,
          duration: context.feedback * 2,
          child: Center(
            child: NoticeCard(partner: partner, detail: notices.detail),
          ),
        ),
        const SizedBox(height: MolyTokens.spaceSm),
        SwitchListTile(
          key: const ValueKey('notices'),
          contentPadding: EdgeInsets.zero,
          title: Text(s.noticesOn(partner.nickname), style: context.text.labelLarge),
          subtitle: Text(notices.blocked ? s.noticesBlocked : s.noticesOnBody, style: context.text.bodySmall),
          value: notices.active,
          onChanged: (on) => control.change(on: on),
        ),
        SwitchListTile(
          key: const ValueKey('notice-detail'),
          contentPadding: EdgeInsets.zero,
          title: Text(s.noticesDetail, style: context.text.labelLarge),
          value: notices.active && notices.detail,
          onChanged: notices.active ? (detail) => control.change(detail: detail) : null,
        ),
      ],
    );
  }
}
