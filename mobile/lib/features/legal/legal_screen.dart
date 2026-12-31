import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/legal.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';

/// The terms or the privacy policy, to read and to keep.
class LegalScreen extends StatefulWidget {
  const LegalScreen(this.document, {super.key});

  final LegalText document;

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  String? _text;

  @override
  void initState() {
    super.initState();
    widget.document.load().then((text) {
      if (mounted) setState(() => _text = text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final title = widget.document == LegalText.terms ? s.legalTerms : s.legalPrivacy;
    final text = _text;
    return MolyPage(
      title: title,
      actions: [
        if (text != null)
          MolyButton.soft(
            s.legalKeep,
            onPressed: () => SharePlus.instance.share(
              ShareParams(subject: '${s.appName}: $title', text: '${s.appName}: $title, ${Legal.version}\n\n$text'),
            ),
          ),
      ],
      children: [
        Text(
          s.legalVersion(
            DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.parse(Legal.version)),
          ),
          style: context.text.bodySmall,
        ),
        const SizedBox(height: MolyTokens.spaceMd),
        if (text != null) ...[
          if (s.localeName != 'en') ...[
            MolyPanel(child: Text(s.legalEnglish)),
            const SizedBox(height: MolyTokens.spaceSm),
          ],
          if (LegalText.isDraft(text)) ...[
            MolyPanel(child: Text(s.legalDraft)),
            const SizedBox(height: MolyTokens.spaceMd),
          ],
          for (final line in text.trim().split('\n'))
            if (line.startsWith('# '))
              MolyHeading(line.substring(2))
            else if (line.startsWith('- '))
              Padding(
                padding: const EdgeInsets.only(bottom: MolyTokens.spaceSm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ExcludeSemantics(child: SizedBox(width: 18, child: Text('•'))),
                    Expanded(child: Text(line.substring(2))),
                  ],
                ),
              )
            else if (line.isEmpty)
              const SizedBox(height: MolyTokens.spaceSm)
            else
              Text(line),
        ],
      ],
    );
  }
}
