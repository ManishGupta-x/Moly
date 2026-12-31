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

/// The code of an invite: always in capitals, whatever the keyboard does. One that is pasted is found also in the middle
/// of the message it came with.
class InviteCode extends TextInputFormatter {
  const InviteCode();

  static const length = 8;

  // As the server makes them, without letters that look like others.
  static const _letter = '[2-9A-HJKMNP-TV-Z]';
  static final _whole = RegExp('(?<![A-Za-z0-9])$_letter{4}[ -]?$_letter{4}(?![A-Za-z0-9])');

  static String _plain(String text) => text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue before, TextEditingValue now) {
    final added = now.text.startsWith(before.text) ? now.text.substring(before.text.length) : now.text;
    if (added.length >= length) {
      final pasted = _plain(_whole.allMatches(added).lastOrNull?[0] ?? added);
      return pasted.length == length ? _end(pasted) : before; // a text without a code
    }
    final code = _plain(now.text);
    // Only larger letters: the keyboard goes on with the word it is putting together.
    if (code.length == now.text.length && code.length <= length) return now.copyWith(text: code);
    return _end(code.length > length ? code.substring(0, length) : code);
  }

  static TextEditingValue _end(String code) => TextEditingValue(
    text: code,
    selection: TextSelection.collapsed(offset: code.length),
  );
}
