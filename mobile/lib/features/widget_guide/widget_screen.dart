import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/platform/widget_bridge.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';

/// Shows what the widget will look like and helps to place it.
class WidgetScreen extends ConsumerStatefulWidget {
  const WidgetScreen({super.key});

  @override
  ConsumerState<WidgetScreen> createState() => _WidgetScreenState();
}

class _WidgetScreenState extends ConsumerState<WidgetScreen> {
  bool _manual = false;
  bool _hidden = false;

  WidgetBridge get _bridge => ref.read(widgetBridgeProvider);

  @override
  void initState() {
    super.initState();
    _bridge.hidden.then((hidden) {
      if (mounted) setState(() => _hidden = hidden);
    });
  }

  bool get _exploring => ref.read(molyProvider).phase == Phase.exploring;

  Future<void> _place(WidgetSize size) async {
    if (_exploring) return showNeedsPartner(context);
    if (!await _bridge.offerToPlace(size) && mounted) setState(() => _manual = true);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final partner = ref.watch(molyProvider).pair?.partner;
    if (partner == null) return const Scaffold();
    return MolyPage(
      title: s.widgetTitle,
      actions: [
        MolyButton(s.widgetSmall, onPressed: () => _place(WidgetSize.small)),
        MolyButton.soft(s.widgetMedium, onPressed: () => _place(WidgetSize.medium)),
        TextButton(onPressed: context.pop, child: Text(s.widgetLater)),
      ],
      children: [
        Text(s.widgetBody(partner.nickname)),
        const SizedBox(height: MolyTokens.spaceLg),
        ExcludeSemantics(
          child: Center(child: _Preview(partner, hidden: _hidden)),
        ),
        const SizedBox(height: MolyTokens.spaceLg),
        if (_manual) ...[MolyPanel(child: Text(s.widgetManual)), const SizedBox(height: MolyTokens.spaceMd)],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.widgetHide, style: context.text.labelLarge),
          subtitle: Text(s.widgetHideBody, style: context.text.bodySmall),
          value: _hidden,
          onChanged: (hidden) async {
            if (_exploring) return showNeedsPartner(context);
            await _bridge.setHidden(hidden);
            if (mounted) setState(() => _hidden = hidden);
          },
        ),
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.partner, {required this.hidden});

  final Person partner;
  final bool hidden;

  @override
  Widget build(BuildContext context) => Container(
    width: 168,
    padding: const EdgeInsets.all(MolyTokens.spaceSm),
    decoration: BoxDecoration(
      color: context.moly.postcard,
      borderRadius: BorderRadius.circular(MolyTokens.radiusPanel),
      boxShadow: const [MolyTokens.postcardShadow],
    ),
    child: Column(
      children: [
        SizedBox.square(
          dimension: 108,
          child: hidden
              ? const MomentIcon('misstoo', size: 72)
              : MolyCharacter(look: partner.look, pose: Pose.of(partner.status)),
        ),
        Text(
          hidden ? Strings.of(context).appName : statusText(Strings.of(context), partner.status),
          style: context.text.bodySmall!.copyWith(color: context.moly.onPostcard, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        if (!hidden && partner.status != null)
          Text(
            statusTime(context, partner.status!),
            style: context.text.bodySmall!.copyWith(color: context.moly.onPostcard),
            textAlign: TextAlign.center,
          ),
      ],
    ),
  );
}
