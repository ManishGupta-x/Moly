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
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
      onChanged: (code) {
        if (code.length == 6) onComplete?.call();
      },
      decoration: decoration,
    );
  }
}
