import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/appearance.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/live_time.dart';
import '../../shared/components/liveliness.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_character.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moly_postcard.dart';
import '../../shared/components/needs_partner.dart';

/// The partner's postcard, what they share, and four small things to send with one tap.
class PartnerScreen extends ConsumerStatefulWidget {
  const PartnerScreen({super.key});

  @override
  ConsumerState<PartnerScreen> createState() => _PartnerScreenState();
}

class _PartnerScreenState extends ConsumerState<PartnerScreen> {
  GestureKind? _sending;

  /// The message lies where the tabs are on the page before. It leaves together with this one.
  @override
  void dispose() {
    hideNote();
    super.dispose();
  }

  Future<void> _send(GestureKind kind, String name) async {
    if (_sending != null) return;
    setState(() => _sending = kind);
    final s = Strings.of(context);
    await attempt(context, ref, () => ref.read(molyProvider.notifier).send(kind), done: s.sentTo(name), low: true);
    if (mounted) setState(() => _sending = null);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final state = ref.watch(molyProvider);
    final pair = state.pair;
    if (pair == null) return const Scaffold();
    final partner = pair.partner;
    final status = partner.status;
    final favorite = ref.watch(appearanceProvider.select((a) => a.reply));
    // A server that knows the newest moments knows this gesture too, which is older.
    final hi = pair.kinds.contains(StatusKind.thinkingOfYou);

    return PopScope(
      onPopInvokedWithResult: (popped, _) => popped ? hideNote() : null,
      child: MolyPage(
        children: [
          const SizedBox(height: MolyTokens.spaceMd),
          Center(
            child: SizedBox(
              width: heroWidth(context),
              child: MolyPostcard(
                frame: ref.watch(styleProvider).frame,
                signature: s.fromPartner(partner.nickname),
                child: MolyCharacter(look: partner.look, pose: Pose.of(status), beat: 0),
              ),
            ),
          ),
          const SizedBox(height: MolyTokens.spaceLg),
          // Like what one shares oneself, on the home page.
          MolyPanel(
            padding: const EdgeInsets.symmetric(horizontal: MolyTokens.spaceMd, vertical: 12),
            child: MergeSemantics(
              child: Row(
                spacing: 12,
                children: [
                  if (status == null)
                    Image.asset('assets/images/moment_none.webp', width: 40, height: 40, excludeFromSemantics: true)
                  else
                    LivelyThing(sways: true, child: MomentPicture(status.kind, size: 40)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(status == null ? s.nothingYet : statusText(s, status), style: context.text.titleMedium),
                        if (status != null) LiveLabel.status(status, style: context.text.bodySmall),
                        if (state.offline && state.syncedAt != null)
                          Text(s.lastUpdated(clockTime(context, state.syncedAt!)), style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          MolyHeading(s.sendLove(partner.nickname)),
          const SizedBox(height: MolyTokens.spaceXs),
          TileGrid(
            children: [
              for (final kind in repliesTo(status?.kind, favorite: favorite, hi: hi))
                PictureTile(
                  key: ValueKey('send-${kind.wire}'),
                  picture: MomentIcon(kind.icon, size: 50),
                  label: kind.label(s),
                  spoken: kind.action(s),
                  busy: kind == _sending,
                  onTap: () => _send(kind, partner.nickname),
                ),
            ],
          ),
          const SizedBox(height: MolyTokens.spaceMd),
        ],
      ),
    );
  }
}
