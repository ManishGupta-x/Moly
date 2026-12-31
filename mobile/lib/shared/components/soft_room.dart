import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Room that opens and closes softly, so that what is below glides instead of jumping. What stood in it can still be seen
/// while it closes, but no longer be tapped.
class SoftRoom extends StatefulWidget {
  const SoftRoom({required this.child, super.key});

  /// Null closes it.
  final Widget? child;

  @override
  State<SoftRoom> createState() => _SoftRoomState();
}

class _SoftRoomState extends State<SoftRoom> with SingleTickerProviderStateMixin {
  /// What was there from the start doesn't open first.
  late final _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: widget.child == null ? 0 : 1,
  );
  late final _size = CurvedAnimation(parent: _open, curve: Curves.easeInOutCubic);

  /// Fades first and closes then, and the other way round when it opens.
  late final _fade = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.35, 1, curve: Curves.easeInOut),
  );
  late Widget? _shown = widget.child;

  @override
  void didUpdateWidget(SoftRoom old) {
    super.didUpdateWidget(old);
    if (widget.child != null) _shown = widget.child;
    if ((widget.child == null) == (old.child == null)) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _open.value = widget.child == null ? 0 : 1;
      _shown = widget.child;
    } else {
      unawaited(widget.child == null ? _close() : _open.forward());
    }
  }

  Future<void> _close() async {
    await _open.reverse().orCancel.catchError((_) {});
    if (mounted && widget.child == null) setState(() => _shown = null);
  }

  @override
  void dispose() {
    _size.dispose();
    _fade.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final closing = widget.child == null;
    return SizeTransition(
      sizeFactor: _size,
      alignment: Alignment.topCenter,
      child: FadeTransition(
        opacity: _fade,
        child: IgnorePointer(
          ignoring: closing,
          child: ExcludeSemantics(
            excluding: closing,
            child: _shown ?? const SizedBox(width: double.infinity),
          ),
        ),
      ),
    );
  }
}
