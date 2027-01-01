import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/catalog.g.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/tokens.g.dart';
import 'moly_page.dart';
import 'sections.dart';

/// Keep what is being tried, or not. For a [BottomBar].
class DecideBar extends StatelessWidget {
  const DecideBar({
    required this.label,
    required this.onKeep,
    this.onCancel,
    this.other,
    this.plan,
    this.hint,
    this.keepKey = const ValueKey('apply'),
    super.key,
  });

  /// What keeping it is called here.
  final String label;
  final Future<void> Function() onKeep;

  /// Null where nothing has been changed that could be taken back.
  final VoidCallback? onCancel;

  /// Something else that can be done with it: what it is called, and how.
  final (String, Future<void> Function())? other;

  /// The plan that it belongs to, when it can't be kept without. Then the plans are offered instead.
  final PlanLevel? plan;

  /// Why it can't be kept.
  final String? hint;
  final Key keepKey;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return FloatingBar(
      hint: hint,
      child: Row(
        spacing: MolyTokens.spaceSm,
        children: [
          if (onCancel case final onCancel?)
            Expanded(
              child: TextButton(key: const ValueKey('cancel'), onPressed: onCancel, child: Text(s.cancel)),
            ),
          if (other case (final label, final onTap)? when plan == null)
            Expanded(
              child: TextButton(
                key: const ValueKey('other'),
                onPressed: onTap,
                child: Text(label, textAlign: TextAlign.center),
              ),
            ),
          Expanded(
            child: switch (plan) {
              final plan? => MolyButton(s.seePlans, onPressed: () => context.push('/plans?plan=${plan.name}')),
              null => MolyButton(label, key: keepKey, onPressed: onKeep),
            },
          ),
        ],
      ),
    );
  }
}
