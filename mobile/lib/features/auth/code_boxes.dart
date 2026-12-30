import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'entry_page.dart';

/// Six boxes for the six digits. Behind them is one ordinary field that nobody sees, so that pasting, the code offered
/// by the phone and screen readers work as everywhere.
class CodeBoxes extends StatefulWidget {
  const CodeBoxes({required this.controller, required this.label, required this.onChanged, this.error, super.key});

  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;
  final String? error;

  static const count = 6;

  @override
  State<CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<CodeBoxes> {
  final _focus = FocusNode();
  late final Timer _blink;
  bool _caret = true;

  @override
  void initState() {
    super.initState();
    // Asking for it in so many words: the field for the address still has the keyboard while its page fades away, and
    // then `autofocus` does nothing.
    typeWhenArrived(context, _focus);
    widget.controller.addListener(_stayAtEnd);
    _blink = Timer.periodic(const Duration(milliseconds: 530), (_) => setState(() => _caret = !_caret));
  }

  /// A tap would put the caret between two digits, where nobody can see it.
  void _stayAtEnd() {
    final code = widget.controller;
    if (code.selection.isCollapsed && code.selection.baseOffset != code.text.length) {
      code.selection = TextSelection.collapsed(offset: code.text.length);
    }
  }

  @override
  void dispose() {
    _blink.cancel();
    widget.controller.removeListener(_stayAtEnd);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EntryLabel(widget.label),
      Stack(
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.controller, _focus]),
              builder: (context, _) {
                final code = widget.controller.text;
                return Row(
                  spacing: 9,
                  children: [
                    for (var i = 0; i < CodeBoxes.count; i++)
                      Expanded(
                        child: _box(i < code.length ? code[i] : null, here: _focus.hasFocus && i == code.length),
                      ),
                  ],
                );
              },
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              alwaysIncludeSemantics: true,
              child: Semantics(
                label: widget.label,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  showCursor: false,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(CodeBoxes.count),
                  ],
                  onChanged: widget.onChanged,
                  decoration: const InputDecoration.collapsed(hintText: null),
                ),
              ),
            ),
          ),
        ],
      ),
      if (widget.error case final error?)
        Padding(
          padding: const EdgeInsets.only(left: 2, top: 8),
          child: Semantics(
            liveRegion: true,
            child: Text(error, style: context.text.bodySmall!.copyWith(color: context.colors.error)),
          ),
        ),
    ],
  );

  Widget _box(String? digit, {required bool here}) {
    final line = widget.error != null
        ? context.colors.error
        : here
        ? context.moly.fill
        : EntryColors.edge;
    return AnimatedContainer(
      duration: context.feedback,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: line, width: here || widget.error != null ? 1.6 : 1),
      ),
      child: digit == null
          ? here
                ? Container(width: 2, height: 24, color: context.moly.fill.withValues(alpha: _caret ? 1 : 0))
                : null
          : TweenAnimationBuilder(
              key: ValueKey(digit),
              tween: Tween<double>(begin: 0.6, end: 1),
              duration: context.feedback,
              curve: Curves.easeOutBack,
              builder: (context, size, child) => Transform.scale(scale: size, child: child),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2, // the boxes keep their size
                child: Text(
                  digit,
                  style: phoneFont(
                    const TextStyle(fontSize: 26, height: 1.2, fontWeight: FontWeight.w600, color: EntryColors.ink),
                  ),
                ),
              ),
            ),
    );
  }
}
