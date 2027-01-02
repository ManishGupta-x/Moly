import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/access.dart';
import '../../core/state/hearts.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/code_field.dart';
import '../../shared/components/moments.dart';
import '../../shared/components/moly_page.dart';

/// Says what deleting means, then asks for a code from the account's own inbox.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _code = TextEditingController();
  bool _codeSent = false;
  String? _error;

  MolyController get _moly => ref.read(molyProvider.notifier);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    try {
      await _moly.requestDeletionCode();
      if (mounted) setState(() => _codeSent = true);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      // The email is most likely on its way, only the answer isn't.
      final late = failure.code == ApiFailure.slow;
      if (late) setState(() => _codeSent = true);
      showNote(context, failureText(Strings.of(context), failure), kind: late ? NoteKind.info : NoteKind.problem);
    }
  }

  Future<void> _delete() async {
    final s = Strings.of(context);
    if (_code.text.length != 6) return setState(() => _error = s.errorCode);
    setState(() => _error = null);
    final overlay = Overlay.of(context, rootOverlay: true); // outlives this page
    try {
      await _moly.deleteAccount(_code.text);
      showNoteIn(overlay, s.deleteDone, kind: NoteKind.done);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failureText(s, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return MolyPage(
      title: s.deleteTitle,
      actions: [
        if (_codeSent) MolyButton(s.deleteAccount, onPressed: _delete),
        MolyButton.soft(_codeSent ? s.codeAgain : s.deleteSendCode, onPressed: _sendCode),
      ],
      children: [
        Text(s.deleteBody),
        if (ref.watch(heartsProvider.select((hearts) => hearts?.balance)) case final balance? when balance > 0) ...[
          const SizedBox(height: MolyTokens.spaceMd),
          Text(s.deleteHearts(balance)),
        ],
        if (ref.watch(accessProvider.select((access) => access.renews))) ...[
          const SizedBox(height: MolyTokens.spaceMd),
          Text(s.deleteSubscription),
        ],
        if (_codeSent) ...[
          const SizedBox(height: MolyTokens.spaceLg),
          Text(s.deleteCodeSent),
          const SizedBox(height: MolyTokens.spaceMd),
          CodeField(controller: _code, error: _error),
        ],
      ],
    );
  }
}
