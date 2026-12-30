import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/legal.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// Agreeing to the terms. Never ticked in advance, and nothing else hides behind the same tick.
class AgreeBox extends StatelessWidget {
  const AgreeBox({required this.agreed, required this.onChanged, this.error, super.key});

  final bool agreed;
  final ValueChanged<bool> onChanged;

  /// Why it can't go on without.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: MolyTokens.minTapSize,
              // The box itself starts where the field above does. Around it there is room for a finger.
              child: Transform.translate(
                offset: const Offset(-11, 0),
                child: Transform.scale(
                  scale: 1.25,
                  child: Checkbox(
                    key: const ValueKey('agree'),
                    semanticLabel: s.agreeTerms(Legal.age, s.legalTerms),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    value: agreed,
                    isError: error != null,
                    onChanged: (on) => onChanged(on!),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                excludeFromSemantics: true, // the box says it
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(!agreed),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _Linked((link) => s.agreeTerms(Legal.age, link), LegalText.terms, s.legalTerms),
                ),
              ),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(left: MolyTokens.minTapSize, top: MolyTokens.spaceXs),
            child: Semantics(
              liveRegion: true,
              child: Text(error!, style: context.text.bodySmall!.copyWith(color: context.colors.error)),
            ),
          ),
      ],
    );
  }
}

/// Tells about the privacy policy where data is asked for. People are informed of it, they don't have to agree to it.
class PrivacyLine extends StatelessWidget {
  const PrivacyLine({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return _Linked(s.privacyLine, LegalText.privacy, s.legalPrivacy);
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
            text: widget.label,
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
