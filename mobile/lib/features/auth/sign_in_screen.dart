import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/components/legal.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';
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
  Animation<double>? _arriving;
  bool _codeSent = false;
  bool _agreed = false;
  String? _error;
  int _reminders = 0;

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
      await _moly.requestCode(email);
      if (mounted) setState(() => _codeSent = true);
    });
  }

  Future<void> _verify() => _attempt(() async {
    final overlay = Overlay.of(context, rootOverlay: true); // outlives this page
    final kept = Strings.of(context).deleteCancelled;
    if (await _moly.verify(_email.text.trim(), _code.text, agreed: _agreed)) showNoteIn(overlay, kept);
  });

  @override
  Widget build(BuildContext context) => PageSteps(step: _codeSent, child: _step(Strings.of(context)));

  Widget _step(Strings s) {
    if (!_codeSent) {
      return EntryPage(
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
        agree: AgreeBox(
          agreed: _agreed,
          reminders: _reminders,
          onChanged: (on) {
            hideNote();
            setState(() => _agreed = on);
          },
        ),
        button: MolyButton(s.sendCode, onPressed: _sendCode, onLocked: _agreed ? null : _remind),
        footer: const PrivacyLine(),
      );
    }
    return EntryPage(
      title: s.codeTitle,
      body: s.codeSentTo(_email.text.trim()),
      field: EntryField(
        key: const ValueKey('code'),
        controller: _code,
        label: s.codeLabel,
        hint: '123456',
        sign: (color) => Icon(Icons.password_rounded, size: 22, color: color),
        error: _error,
        keyboard: TextInputType.number,
        autofill: const [AutofillHints.oneTimeCode],
        digits: 6,
        onChanged: (code) {
          if (code.length == 6) unawaited(_verify());
        },
      ),
      button: MolyButton(s.codeSubmit, onPressed: _verify),
      footer: TextButton(
        onPressed: () => _attempt(() async {
          await _moly.requestCode(_email.text.trim());
          if (mounted) showNote(context, s.codeResent, low: true);
        }),
        child: Text(s.codeAgain),
      ),
    );
  }
}
