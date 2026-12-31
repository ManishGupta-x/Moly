import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';

/// Takes the six digits from an email.
class CodeField extends StatelessWidget {
  const CodeField({required this.controller, this.error, this.onComplete, super.key});

  final TextEditingController controller;
  final String? error;

  /// Called with the sixth digit. Leave it out where a slip would be costly.
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final decoration = InputDecoration(labelText: Strings.of(context).codeLabel, hintText: '123456', errorText: error);
    return TextField(
      key: const ValueKey('code'),
      controller: controller,
      autofocus: true,
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        const PastedCode(6),
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      onChanged: (code) {
        if (code.length == 6) onComplete?.call();
      },
      decoration: decoration,
    );
  }
}

/// A code that is pasted is taken whole, whatever was typed before, and also when the rest of the email's line or a gap
/// in the middle came along.
class PastedCode extends TextInputFormatter {
  const PastedCode(this.length);

  final int length;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue before, TextEditingValue now) {
    final added = now.text.startsWith(before.text) ? now.text.substring(before.text.length) : now.text;
    if (added.length < length) return now;
    final code =
        RegExp('(?<!\\d)\\d{$length}(?!\\d)').stringMatch(added) ??
        RegExp('\\d{$length}').stringMatch(added.replaceAll(RegExp(r'(?<=\d)[\s-]+(?=\d)'), ''));
    return code == null
        ? now
        : TextEditingValue(
            text: code,
            selection: TextSelection.collapsed(offset: length),
          );
  }
}
