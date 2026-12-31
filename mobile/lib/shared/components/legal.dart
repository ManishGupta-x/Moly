import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/legal.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// Agreeing to the terms. Never ticked in advance, and nothing else hides behind the same tick.
class AgreeBox extends StatelessWidget {
  const AgreeBox({required this.agreed, required this.onChanged, this.reminders = 0, super.key});

  final bool agreed;
  final ValueChanged<bool> onChanged;

  /// How often someone wanted to go on without it. Each time the box moves a little, to be found.
  final int reminders;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final colors = context.colors;
    final missing = reminders > 0 && !agreed;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: MolyTokens.minTapSize),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: AlignmentDirectional.centerStart,
        children: [
          GestureDetector(
            excludeFromSemantics: true, // the box says it
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(!agreed),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 35),
              child: _Linked((link) => s.agreeTerms(Legal.age, link), LegalText.terms, s.legalTerms),
            ),
          ),
          // What is seen of it starts at the edge. Around it there is room for a finger.
          PositionedDirectional(
            start: -12.5,
            child: SizedBox.square(
              dimension: MolyTokens.minTapSize,
              child: Transform.scale(
                scale: 1.28,
                child: Checkbox(
                  key: const ValueKey('agree'),
                  semanticLabel: s.agreeTerms(Legal.age, s.legalTerms),
                  shape: const CircleBorder(),
                  side: BorderSide(
                    color: missing ? colors.error : colors.onSecondary.withValues(alpha: 0.5),
                    width: missing ? 1.8 : 1.2,
                  ),
                  fillColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected) ? context.moly.fill : colors.secondary,
                  ),
                  value: agreed,
                  onChanged: (on) => onChanged(on!),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return TweenAnimationBuilder(
      key: ValueKey(reminders),
      tween: Tween<double>(begin: reminders == 0 ? 1 : 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 420),
      builder: (context, t, row) => Transform.translate(offset: Offset(sin(t * pi * 5) * 6 * (1 - t), 0), child: row),
      child: row,
    );
  }
}

/// Leads to the privacy policy from where data is asked for. People are informed of it, they don't have to agree to it.
class PrivacyLine extends StatelessWidget {
  const PrivacyLine({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;
    return TextButton.icon(
      onPressed: () => context.push(LegalText.privacy.path),
      icon: Icon(Icons.lock_rounded, size: 15, color: context.colors.onSurface.withValues(alpha: 0.65)),
      label: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: color.withValues(alpha: 0.6))),
        ),
        child: Text(
          Strings.of(context).legalPrivacy,
          style: context.text.bodySmall!.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Both texts side by side, for pages that only have to offer them.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final (text, label) in [(LegalText.terms, s.legalTerms), (LegalText.privacy, s.legalPrivacy)])
          TextButton(onPressed: () => context.push(text.path), child: Text(label)),
      ],
    );
  }
}

/// A sentence with one link in it.
class _Linked extends StatefulWidget {
  const _Linked(this.sentence, this.text, this.label);

  final String Function(String link) sentence;
  final LegalText text;
  final String label;

  @override
  State<_Linked> createState() => _LinkedState();
}

class _LinkedState extends State<_Linked> {
  static const _mark = '\u0000';

  late final _open = TapGestureRecognizer()..onTap = () => context.push(widget.text.path);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final around = widget.sentence(_mark).split(_mark);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: around.first),
          TextSpan(
            text: widget.label.replaceAll(' ', '\u00A0'), // stays together on one line
            recognizer: _open,
            style: TextStyle(
              color: context.colors.primary,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: context.colors.primary,
            ),
          ),
          TextSpan(text: around.last),
        ],
      ),
      style: context.text.bodySmall,
    );
  }
}
