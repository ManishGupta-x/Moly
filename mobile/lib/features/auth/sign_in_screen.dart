import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/components/legal.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';
import 'code_boxes.dart';
import 'entry_page.dart';

/// Email, then code. New and returning people take the same two steps, and both agree to the terms: an address that
/// Moly doesn't know becomes a new account either way.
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
  bool _codeSent = false;
  bool _agreed = false;
  String? _error;
  int _reminders = 0;

  /// The step before this one, where the heart of the track sets off.
  int _from = 0;

  MolyController get _moly => ref.read(molyProvider.notifier);

  @override
  void initState() {
    super.initState();
    typeWhenArrived(context, _emailField, unless: () => _codeSent || _email.text.isNotEmpty);
  }

  @override
  void dispose() {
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

  /// True when the answer is late. The email is most likely on its way then, so the boxes for its code are needed all the same.
  Future<bool> _askForCode(String email) async {
    try {
      await _moly.requestCode(email);
      return false;
    } on ApiFailure catch (failure) {
      if (failure.code != ApiFailure.slow) rethrow;
      return true;
    }
  }

  void _remind() {
    setState(() => _reminders++);
    showNote(context, Strings.of(context).agreeMissing, low: true);
  }

  Future<void> _sendCode() async {
    if (!_agreed) return _remind(); // the keyboard has a key for it too
    final s = Strings.of(context);
    final email = _email.text.trim();
    // Only catches slips. The server and the inbox decide.
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = s.emailInvalid);
      return;
    }
    await _attempt(() async {
      final late = await _askForCode(email);
      if (!mounted) return;
      if (late) showNote(context, s.errorSlow, low: true);
      setState(() {
        _codeSent = true;
        _from = 1;
      });
    });
  }

  /// Back to the address, which stays as it was typed.
  void _changeEmail() {
    hideNote();
    _code.clear();
    setState(() {
      _codeSent = false;
      _from = 2;
      _error = null;
    });
  }

  Future<void> _verify() => _attempt(() async {
    final overlay = Overlay.of(context, rootOverlay: true); // outlives this page
    final kept = Strings.of(context).deleteCancelled;
    final verified = await _moly.verify(_email.text.trim(), _code.text, agreed: _agreed);
    if (verified) showNoteIn(overlay, kept, kind: NoteKind.done);
    // Whoever comes from the preview and has a partner may stay on the page below this one. So nothing would take this one
    // away, and it has to leave by itself.
    if (mounted && ref.read(molyProvider).phase == Phase.paired) context.go('/');
  });

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_codeSent,
    onPopInvokedWithResult: (popped, _) => popped ? null : _changeEmail(),
    child: PageSteps(step: _codeSent, child: _step(Strings.of(context))),
  );

  Widget _step(Strings s) {
    // Someone who has an account is in after the code. Only a new one needs a name.
    final steps = widget.isNew ? 3 : 2;
    if (!_codeSent) {
      return EntryPage(
        step: 1,
        of: steps,
        from: _from,
        title: widget.isNew ? s.signUpTitle : s.signInTitle,
        body: s.emailHelp,
        more: s.emailHelpMore,
        field: EntryField(
          key: const ValueKey('email'),
          controller: _email,
          focus: _emailField,
          label: s.emailLabel,
          hint: s.emailHint,
          sign: MailSign.new,
          error: _error,
          keyboard: TextInputType.emailAddress,
          autofill: const [AutofillHints.email],
          action: TextInputAction.go,
          onSubmitted: (_) => _sendCode(),
        ),
        below: AgreeBox(
          agreed: _agreed,
          reminders: _reminders,
          onChanged: (on) {
            hideNote();
            setState(() => _agreed = on);
          },
        ),
        button: MolyButton(s.sendCode, onPressed: _sendCode, onLocked: _agreed ? null : _remind, onward: true),
        footer: const PrivacyLine(),
      );
    }
    return EntryPage(
      step: 2,
      of: steps,
      from: _from,
      onBack: _changeEmail,
      title: s.codeTitle,
      body: s.codeHelp,
      strong: _email.text.trim(),
      field: CodeBoxes(
        key: const ValueKey('code'),
        controller: _code,
        label: s.codeLabel,
        error: _error,
        onChanged: (code) {
          if (code.length == CodeBoxes.count) {
            unawaited(_verify());
          } else if (_error != null) {
            setState(() => _error = null);
          }
        },
      ),
      below: Column(
        children: [
          EntryNote(s.codeMissing, align: TextAlign.center),
          TextButton(
            onPressed: () => _attempt(() async {
              final late = await _askForCode(_email.text.trim());
              if (!mounted) return;
              showNote(
                context,
                late ? s.errorSlow : s.codeResent,
                kind: late ? NoteKind.info : NoteKind.done,
                low: true,
              );
            }),
            child: Text(s.codeResend),
          ),
        ],
      ),
      button: MolyButton(s.codeSubmit, onPressed: _verify, onward: true),
      footer: TextButton(onPressed: _changeEmail, child: Text(s.codeChangeEmail)),
    );
  }
}
