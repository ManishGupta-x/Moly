import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/model/models.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import 'how_long.dart';
import 'live_time.dart';
import 'liveliness.dart';
import 'moly_page.dart';
import 'moments.dart';
import 'names.dart';
import 'needs_partner.dart';
import 'soft_room.dart';

/// Asks before a new moment takes the place of a different one. True when it may go ahead.
Future<bool> mayReplace(BuildContext context, WidgetRef ref, Moment kind, {bool always = false}) async {
  final s = Strings.of(context);
  final pair = ref.read(molyProvider).pair;
  if (pair == null) return false;
  final active = pair.me.status;
  if (active == null || active.kind == kind) return true;
  // From home only a running meeting or the like is worth a question. The editor always asks.
  if (!always && active.kind?.group != MomentGroup.focus) return true;
  return ask(
    context,
    title: s.replaceTitle(statusText(s, active)),
    body: s.replaceBody(pair.partner.nickname, kind.label(s)),
    yes: s.replaceYes,
  );
}

/// Asks how much longer something runs that is already shared.
Future<void> moveEnd(BuildContext context, WidgetRef ref, Status status) async {
  final until = await askHowLong(context, status.kind!, ends: status.expiresAt);
  if (until == null || !context.mounted) return;
  await attempt(
    context,
    ref,
    () => ref.read(molyProvider.notifier).changeEnd(status, until),
    done: Strings.of(context).endMovedNote(clockTime(context, until)),
  );
}

/// What I'm sharing right now, how long it still lasts, and everything one can do about it.
class MyMoment extends ConsumerWidget {
  const MyMoment({this.brief = false, this.above = 0, super.key});

  /// Only what it is and how to end it, where something else is chosen below.
  final bool brief;

  /// Space that comes and goes together with it.
  final double above;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pair = ref.watch(molyProvider.select((moly) => moly.pair));
    final status = pair?.me.status;
    return SoftRoom(
      child: pair == null || status == null
          ? null
          : Padding(
              padding: EdgeInsets.only(top: above),
              child: _Card(pair, status, brief: brief),
            ),
    );
  }
}

/// Keeps what it was given, so that it can still be read while it closes.
class _Card extends ConsumerWidget {
  const _Card(this.pair, this.status, {required this.brief});

  final Pair pair;
  final Status status;
  final bool brief;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final moly = ref.read(molyProvider.notifier);
    final timed = status.kind?.hasEnd ?? false;

    final more = timed && pair.canChangeEnd && !brief;
    final quiet = context.text.bodySmall;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          statusText(s, status),
          semanticsLabel: '${s.yourMoment}: ${statusText(s, status)}',
          style: context.text.titleMedium,
        ),
        if (more)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: MolyTokens.spaceXs,
            children: [
              Flexible(child: LiveLabel.left(status.expiresAt, style: quiet)),
              Icon(Icons.edit_outlined, size: 14, color: context.colors.primary),
            ],
          )
        else if (timed)
          Text(s.until(clockTime(context, status.expiresAt)), style: quiet)
        else
          LiveLabel.ago(status.createdAt, style: quiet),
      ],
    );
    final what = Row(
      spacing: 12,
      children: [
        LivelyThing(sways: true, child: MomentPicture(status.kind, size: 40)),
        Expanded(child: words),
      ],
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (more)
          SmallButton(
            key: const ValueKey('extend'),
            label: s.addMinutes(15),
            onPressed: () => attempt(context, ref, () => moly.extend(status, const Duration(minutes: 15))),
            child: Text('+${durationShort(s, 15)}'),
          ),
        SmallButton(
          key: const ValueKey('end-now'),
          label: s.endNow,
          onPressed: () async {
            final yes = await ask(
              context,
              title: s.endTitle(statusText(s, status)),
              body: s.endBody(pair.partner.nickname),
              yes: s.endNow,
            );
            if (yes && context.mounted) await attempt(context, ref, moly.clearStatus, done: s.endedNote);
          },
          child: const Icon(Icons.close_rounded, size: 20),
        ),
      ],
    );
    return MolyPanel(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MolyTokens.spaceMd,
        MolyTokens.spaceSm,
        MolyTokens.spaceSm,
        MolyTokens.spaceSm,
      ).resolve(Directionality.of(context)),
      child: LayoutBuilder(
        builder: (context, room) {
          // The time itself is what one taps to move the end.
          final left = !more
              ? what
              : Semantics(
                  button: true,
                  hint: s.changeEnd,
                  child: InkWell(
                    key: const ValueKey('change-end'),
                    borderRadius: BorderRadius.circular(MolyTokens.radiusPanel - MolyTokens.spaceSm),
                    onTap: () => moveEnd(context, ref, status),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: MolyTokens.minTapSize),
                      child: what,
                    ),
                  ),
                );
          // Beside each other, unless a small phone or large text leaves the words too little room.
          final needs = MediaQuery.textScalerOf(context).scale(more ? 270 : 180);
          return room.maxWidth >= needs
              ? Row(
                  children: [
                    Expanded(child: left),
                    buttons,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    left,
                    Align(alignment: AlignmentDirectional.centerEnd, child: buttons),
                  ],
                );
        },
      ),
    );
  }
}

/// Small and soft to look at, and still easy to hit.
class SmallButton extends StatefulWidget {
  const SmallButton({required this.label, required this.onPressed, required this.child, this.color, super.key});

  /// Read aloud, and shown while it is held.
  final String label;
  final Future<void> Function() onPressed;
  final Widget child;

  /// Where the colour of the theme can't be read.
  final Color? color;

  @override
  State<SmallButton> createState() => _SmallButtonState();
}

class _SmallButtonState extends State<SmallButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.label,
    excludeFromSemantics: true,
    child: Semantics(
      label: widget.label,
      excludeSemantics: true,
      button: true,
      enabled: !_busy,
      onTap: _busy ? null : _press,
      child: TextButton(
        style: TextButton.styleFrom(
          textStyle: buttonFont(14),
          foregroundColor: widget.color ?? context.colors.primary,
          backgroundColor: (widget.color ?? context.colors.primary).withValues(alpha: 0.09),
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(horizontal: widget.child is Icon ? 0 : 12),
          minimumSize: const Size.square(36),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        onPressed: _busy ? null : _press,
        child: widget.child,
      ),
    ),
  );

  Future<void> _press() async {
    setState(() => _busy = true);
    await widget.onPressed();
    if (mounted) setState(() => _busy = false);
  }
}
