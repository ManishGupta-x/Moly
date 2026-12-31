import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A swipe to the right goes back, from anywhere on a page, just like its arrow. The page stays under the finger, and the
/// one below appears. Let go early, and it comes back.
///
/// Rows that scroll sideways keep their own swipes. There it works from the left edge. On Android the edges belong to the
/// phone's own back gesture, on both sides. It moves the page in the same way.
class SwipeBack extends StatefulWidget {
  /// Leaves [route] the way the arrow does. Without a finger the page changes with the route's animation. With one it
  /// only moves, because two pages that shine through each other can't be read.
  const SwipeBack.route(PageRoute<dynamic> this.route, {required this.builder, super.key}) : onBack = null;

  /// For a page whose arrow does something of its own, like going back one step.
  SwipeBack.to(VoidCallback this.onBack, {required Widget child, super.key}) : route = null, builder = ((_) => child);

  final PageRoute<dynamic>? route;
  final VoidCallback? onBack;
  final Widget Function(Animation<double> animation) builder;

  @override
  State<SwipeBack> createState() => _SwipeBackState();
}

class _SwipeBackState extends State<SwipeBack> with WidgetsBindingObserver {
  /// About those of the phone itself.
  static const _corners = BorderRadius.all(Radius.circular(44));

  /// How far the finger has come, in pixels.
  double _pulled = 0;

  /// The finger has the page.
  bool _held = false;

  /// Android's own gesture has the page. It begins as an ordinary touch, which Android then takes away from the app: what
  /// comes of that touch no longer counts.
  bool _androids = false;

  /// Only a swipe moves the page sideways. With the arrow nothing slides.
  bool _following = false;

  /// Where the page goes to: 1 is the right.
  int _side = 1;

  NavigatorState? _navigator;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.route?.animation?.addStatusListener(_settled);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.route?.animation?.removeStatusListener(_settled);
    if (_held) {
      final navigator = _navigator;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (navigator?.mounted ?? false) navigator!.didStopUserGesture();
      });
    }
    super.dispose();
  }

  void _settled(AnimationStatus status) {
    if (status.isCompleted && _following && !_held && mounted) setState(() => _following = false);
  }

  double get _width => context.size?.width ?? 400;
  int get _forward => Directionality.of(context) == TextDirection.ltr ? 1 : -1;

  void _move(DragUpdateDetails drag) {
    if (_androids) return;
    _pulled += drag.primaryDelta! * _forward;
    if (widget.route == null || !_held && (_pulled <= 0 || !_take(_forward))) return;
    _follow();
  }

  void _release(double velocity) {
    if (_androids) return;
    final far = _pulled > _width * 0.3;
    final back = velocity.abs() > 300 ? velocity > 0 && _pulled > 0 : far;
    if (widget.onBack case final onBack?) {
      _pulled = 0;
      return back ? onBack() : null;
    }
    _letGo(back: back);
  }

  // Android's own back gesture. Android decides when it is one, and whether it was far enough.

  @override
  bool handleStartBackGesture(PredictiveBackEvent event) {
    if (event.isButtonEvent || !(widget.route?.isCurrent ?? false)) return false;
    final side = event.swipeEdge == SwipeEdge.left ? 1 : -1;
    if (_held) {
      setState(() => _side = side);
    } else if (!_take(side)) {
      return false;
    }
    return _androids = true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent event) {
    final finger = event.touchOffset;
    if (!_held || finger == null) return;
    final x = finger.dx / View.of(context).devicePixelRatio;
    _pulled = _side == 1 ? x : _width - x;
    _follow();
  }

  @override
  void handleCommitBackGesture() {
    _androids = false;
    _letGo(back: true);
  }

  @override
  void handleCancelBackGesture() {
    _androids = false;
    _letGo(back: false);
  }

  /// Puts the page under the finger, if it may go at all.
  bool _take(int side) {
    final route = widget.route!;
    if (!route.popGestureEnabled) return false;
    _navigator = route.navigator;
    _held = true;
    setState(() {
      _following = true;
      _side = side;
    });
    route.handleStartBackGesture(progress: 1);
    return true;
  }

  void _follow() => widget.route!.handleUpdateBackGestureProgress(progress: (1 - _pulled / _width).clamp(0.01, 1));

  void _letGo({required bool back}) {
    _pulled = 0;
    if (!_held) return;
    _held = false;
    final route = widget.route!;
    final navigator = _navigator!;
    if (!back || !route.isCurrent) return route.handleCancelBackGesture();
    // Goes on from where the finger has left it.
    final animation = route.animation!;
    navigator.pop();
    if (animation.isDismissed) return navigator.didStopUserGesture();
    void done(AnimationStatus status) {
      if (status.isAnimating) return;
      animation.removeStatusListener(done);
      navigator.didStopUserGesture();
    }

    animation.addStatusListener(done);
  }

  Widget _detector({Widget? child}) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true, // the arrow is there for that
    onHorizontalDragStart: (_) => _pulled = 0,
    onHorizontalDragUpdate: _move,
    onHorizontalDragEnd: (drag) => _release(drag.velocity.pixelsPerSecond.dx * _forward),
    onHorizontalDragCancel: () => _release(0),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final animation = widget.route?.animation ?? kAlwaysCompleteAnimation;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        _detector(
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(_following ? (1 - animation.value) * _side : 0, 0),
              child: child,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: _corners,
                boxShadow: [if (_following) const BoxShadow(color: Color(0x33000000), blurRadius: 28)],
              ),
              child: ClipRRect(
                borderRadius: _corners,
                clipBehavior: _following ? Clip.antiAlias : Clip.none,
                child: widget.builder(_following ? kAlwaysCompleteAnimation : animation),
              ),
            ),
          ),
        ),
        // Lies above everything, so that it also wins against rows that scroll sideways.
        PositionedDirectional(start: 0, top: 0, bottom: 0, width: 24, child: _detector()),
      ],
    );
  }
}
