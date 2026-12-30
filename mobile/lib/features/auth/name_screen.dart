import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/character_art.dart';
import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/moly_controller.dart';
import '../../shared/components/legal.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/moments.dart';
import 'entry_page.dart';

/// The last step to an account. The name is saved with a character to start from, the one from the preview if there was
/// one, and the page for characters comes right after.
class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  final _name = TextEditingController();
  final _field = FocusNode();
  String? _error;

  /// An unfinished account from before was never asked about the terms. Nobody gets further without them.
  late final bool _asks = !ref.read(molyProvider).agreed;
  bool _agreed = false;
  int _reminders = 0;

  MolyController get _moly => ref.read(molyProvider.notifier);

  @override
  void initState() {
    super.initState();
    typeWhenArrived(context, _field);
    _moly.guestCharacter.then((guest) {
      if (mounted && guest != null && _name.text.isEmpty) _name.text = guest.nickname;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _field.dispose();
    super.dispose();
  }

  void _remind() {
    setState(() => _reminders++);
    showNote(context, Strings.of(context).agreeMissing, low: true);
  }

  Future<void> _create() async {
    if (_asks && !_agreed) return _remind();
    final s = Strings.of(context);
    final name = _name.text.trim();
    setState(() => _error = name.isEmpty ? s.nicknameMissing : null);
    if (_error != null) return _field.requestFocus();
    try {
      final look = (await _moly.guestCharacter)?.look ?? (await ref.read(manifestProvider.future)).defaults;
      if (_asks) await _moly.agree();
      await _moly.saveCharacter(name, look);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _error = failureText(s, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return EntryPage(
      step: 3,
      of: 3,
      from: 2,
      // The code is used up, so the way back begins anew.
      onBack: _moly.logOut,
      title: s.nameTitle,
      body: s.nameHelp,
      field: EntryField(
        key: const ValueKey('name'),
        controller: _name,
        focus: _field,
        label: s.nameLabel,
        hint: s.nameHint,
        sign: PersonSign.new,
        error: _error,
        keyboard: TextInputType.name,
        capitals: TextCapitalization.words,
        autofill: const [AutofillHints.givenName],
        action: TextInputAction.go,
        most: 24,
        onSubmitted: (_) => _create(),
      ),
      below: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EntryNote(s.nameLater),
          if (_asks) ...[
            const SizedBox(height: 10),
            AgreeBox(
              agreed: _agreed,
              reminders: _reminders,
              onChanged: (on) {
                hideNote();
                setState(() => _agreed = on);
              },
            ),
          ],
        ],
      ),
      button: MolyButton(s.nameSubmit, onPressed: _create, onLocked: _asks && !_agreed ? _remind : null, onward: true),
      // The way out for someone who doesn't agree.
      footer: _asks
          ? Wrap(
              alignment: WrapAlignment.center,
              children: [
                const PrivacyLine(),
                TextButton(onPressed: () => context.push('/delete-account'), child: Text(s.deleteAccount)),
              ],
            )
          : null,
    );
  }
}
