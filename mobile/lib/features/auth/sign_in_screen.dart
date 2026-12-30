import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/code_field.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';

/// Email, then code. New and returning people take the same two steps.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({required this.isNew, super.key});

  final bool isNew;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _emailField = FocusNode();
  Animation<double>? _arriving;
  bool _codeSent = false;
  String? _error;

  MolyController get _moly => ref.read(molyProvider.notifier);

  @override
  void initState() {
    super.initState();
    // In its very first frame a page is measured out of sight and claims to have arrived already.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _arriving = ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
      _arriving!.addStatusListener(_type);
      _type(_arriving!.status);
    });
  }

  /// Brings up the keyboard once the page is there. Both at the same time would stutter.
  void _type(AnimationStatus status) {
    if (status.isCompleted && !_codeSent && _email.text.isEmpty) _emailField.requestFocus();
  }

  @override
  void dispose() {
    _arriving?.removeStatusListener(_type);
    _emailField.dispose();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _attempt(Future<void> Function() action) async {
    setState(() => _error = null);
    try {
      await action();
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failureText(Strings.of(context), failure));
    }
  }

  Future<void> _sendCode() async {
    final email = _email.text.trim();
    // Only catches slips. The server and the inbox decide.
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = Strings.of(context).emailInvalid);
      return;
    }
    await _attempt(() async {
      await _moly.requestCode(email);
      if (mounted) setState(() => _codeSent = true);
    });
  }

  Future<void> _verify() => _attempt(() async {
    final overlay = Overlay.of(context, rootOverlay: true); // outlives this page
    final kept = Strings.of(context).deleteCancelled;
    if (await _moly.verify(_email.text.trim(), _code.text)) showNoteIn(overlay, kept);
  });

  @override
  Widget build(BuildContext context) => PageSteps(step: _codeSent, child: _step(Strings.of(context)));

  Widget _step(Strings s) {
    if (!_codeSent) {
      return MolyPage(
        title: widget.isNew ? s.signUpTitle : s.signInTitle,
        actions: [MolyButton(s.sendCode, onPressed: _sendCode)],
        children: [
          Text(s.emailHelp),
          const SizedBox(height: MolyTokens.spaceLg),
          TextField(
            key: const ValueKey('email'),
            controller: _email,
            focusNode: _emailField,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendCode(),
            decoration: InputDecoration(labelText: s.emailLabel, errorText: _error),
          ),
        ],
      );
    }
    return MolyPage(
      title: s.codeTitle,
      actions: [
        MolyButton(s.codeSubmit, onPressed: _verify),
        MolyButton.soft(
          s.codeAgain,
          onPressed: () => _attempt(() async {
            await _moly.requestCode(_email.text.trim());
            if (mounted) showNote(context, s.codeResent);
          }),
        ),
      ],
      children: [
        Text(s.codeSentTo(_email.text.trim())),
        const SizedBox(height: MolyTokens.spaceLg),
        CodeField(controller: _code, error: _error, onComplete: _verify),
      ],
    );
  }
}
