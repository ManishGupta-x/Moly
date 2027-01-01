import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/model/models.dart';

/// Whether large characters breathe and sway. Only `main` switches it on, and not for someone who wants less motion.
final livelyProvider = Provider((_) => false);

/// How someone in a pose moves. Rates are breaths or swings in a second, the rest parts of the figure's size.
typedef Manner = ({double breath, double depth, double swing, double reach});

/// What a small part of a drawing does by itself.
enum Doing {
  /// A hand that waves for a moment, and again after a while.
  wave,

  /// A heart, twice in a row and then a rest.
  beat,

  /// A phone that rings.
  ring,

  /// A pencil.
  write,

  /// Arms that ask for a hug.
  reach,

  /// A controller that is steered with.
  play,
}

/// A part that does something: what, where its middle is and how large it is, in parts of the picture's size.
class Detail {
  const Detail(this.doing, this.x, this.y, this.size);

  final Doing doing;
  final double x;
  final double y;
  final double size;

  /// Where things are in the drawings. For a character that isn't listed the whole figure still moves.
  static const _drawn = <String, Map<Pose, List<Detail>>>{
    'bun': {
      Pose.awake: [Detail(Doing.wave, 0.30, 0.49, 0.075)],
      Pose.onMyWay: [Detail(Doing.wave, 0.24, 0.464, 0.075)],
      Pose.inMeeting: [Detail(Doing.wave, 0.264, 0.493, 0.07)],
      Pose.heartHug: [Detail(Doing.beat, 0.504, 0.615, 0.15)],
      Pose.missingYou: [Detail(Doing.beat, 0.464, 0.607, 0.17)],
      Pose.freeForCall: [Detail(Doing.ring, 0.657, 0.464, 0.08)],
      Pose.studying: [Detail(Doing.write, 0.43, 0.61, 0.06)],
      Pose.gaming: [Detail(Doing.play, 0.505, 0.64, 0.105)],
      Pose.needHug: [Detail(Doing.reach, 0.314, 0.59, 0.10), Detail(Doing.reach, 0.686, 0.59, 0.10)],
    },
    'kit': {
      Pose.awake: [Detail(Doing.wave, 0.696, 0.536, 0.07)],
      Pose.onMyWay: [Detail(Doing.wave, 0.30, 0.464, 0.075)],
      Pose.inMeeting: [Detail(Doing.wave, 0.271, 0.514, 0.07)],
      Pose.heartHug: [Detail(Doing.beat, 0.51, 0.636, 0.15)],
      Pose.missingYou: [Detail(Doing.beat, 0.5, 0.60, 0.15)],
      Pose.freeForCall: [Detail(Doing.ring, 0.657, 0.50, 0.08)],
      Pose.studying: [Detail(Doing.write, 0.443, 0.64, 0.06)],
      Pose.gaming: [Detail(Doing.play, 0.504, 0.655, 0.105)],
      Pose.needHug: [Detail(Doing.reach, 0.257, 0.60, 0.10), Detail(Doing.reach, 0.707, 0.593, 0.10)],
    },
    'bunny': {
      Pose.awake: [Detail(Doing.wave, 0.302, 0.515, 0.075)],
      Pose.onMyWay: [Detail(Doing.wave, 0.27, 0.50, 0.075)],
      Pose.inMeeting: [Detail(Doing.wave, 0.276, 0.535, 0.07)],
      Pose.heartHug: [Detail(Doing.beat, 0.492, 0.62, 0.15)],
      Pose.missingYou: [Detail(Doing.beat, 0.494, 0.615, 0.17)],
      Pose.freeForCall: [Detail(Doing.ring, 0.65, 0.497, 0.08)],
      Pose.studying: [Detail(Doing.write, 0.41, 0.60, 0.06)],
      Pose.gaming: [Detail(Doing.play, 0.494, 0.617, 0.105)],
      Pose.needHug: [Detail(Doing.reach, 0.334, 0.60, 0.10), Detail(Doing.reach, 0.661, 0.60, 0.10)],
    },
    'cocoa': {
      Pose.awake: [Detail(Doing.wave, 0.726, 0.483, 0.07)],
      Pose.onMyWay: [Detail(Doing.wave, 0.267, 0.466, 0.075)],
      Pose.inMeeting: [Detail(Doing.wave, 0.274, 0.517, 0.07)],
      Pose.heartHug: [Detail(Doing.beat, 0.508, 0.622, 0.15)],
      Pose.missingYou: [Detail(Doing.beat, 0.513, 0.61, 0.15)],
      Pose.freeForCall: [Detail(Doing.ring, 0.689, 0.455, 0.08)],
      Pose.studying: [Detail(Doing.write, 0.415, 0.582, 0.06)],
      Pose.gaming: [Detail(Doing.play, 0.522, 0.622, 0.105)],
      Pose.needHug: [Detail(Doing.reach, 0.30, 0.582, 0.10), Detail(Doing.reach, 0.717, 0.582, 0.10)],
    },
  };

  static List<Detail> of(Look look, Pose pose) =>
      (_drawn[look.avatar] ?? _drawn[look.choices['base']])?[pose] ?? const [];

  /// Something that lasts [long] seconds, begins and ends softly, and comes back [every] so many seconds.
  static double _now(double time, {required double every, required double long}) {
    final since = time % every;
    return since < long ? sin(pi * since / long) : 0;
  }

  /// How far it is moved, [time] seconds after the picture appeared.
  Offset at(double px, double py, double time) {
    final (dx, dy) = (px - x, py - y);
    final near = exp(-(dx * dx + dy * dy) / (size * size));
    if (near < 0.004) return Offset.zero;
    // Turns around the wrist, which is below the hand.
    Offset turned(double angle) => Offset(-angle * (dy - size), angle * dx) * near;
    switch (doing) {
      case Doing.wave:
        return turned(0.34 * sin(2 * pi * 2.1 * (time % 5.6)) * _now(time, every: 5.6, long: 1.9));
      case Doing.ring:
        return turned(0.10 * sin(2 * pi * 8 * (time % 4.2)) * _now(time, every: 4.2, long: 0.9));
      case Doing.write:
        final hand = _now(time, every: 4.4, long: 2.8);
        return Offset(0.007 * sin(2 * pi * 1.5 * time), 0.003 * sin(2 * pi * 3 * time)) * (hand * near);
      case Doing.play:
        final keen = _now(time, every: 5.2, long: 3.4);
        final steer = 0.11 * sin(2 * pi * 0.9 * time) + 0.03 * sin(2 * pi * 3.7 * time);
        return (Offset(-steer * dy, steer * dx) + Offset(0, 0.003 * sin(2 * pi * 4.3 * time))) * (keen * near);
      case Doing.reach:
        final open = 0.5 - 0.5 * cos(2 * pi * 0.42 * time);
        return Offset(x < 0.5 ? -0.014 : 0.014, -0.012) * (open * near);
      case Doing.beat:
        final since = time % 1.2;
        double knock(double when, double wide) => exp(-pow((since - when) / wide, 2)).toDouble();
        return Offset(dx, dy) * (0.14 * (knock(0.14, 0.075) + 0.55 * knock(0.38, 0.09)) * near);
    }
  }
}

/// How a character moves while nothing happens, and how it springs when something does. The feet always stay where they
/// are, and the higher a part is, the further it goes and the later it follows. So hair and head seem to have weight.
class Liveliness extends ChangeNotifier {
  Liveliness(Pose pose, {double beat = 0})
    : _now = manners[pose]!,
      _wanted = manners[pose]!,
      _pace = 1 - 0.09 * beat,
      _breath = beat * pi,
      _swing = beat * 2.2;

  static const manners = <Pose, Manner>{
    Pose.neutral: (breath: 0.27, depth: 0.016, swing: 0.13, reach: 0.013),
    Pose.awake: (breath: 0.32, depth: 0.017, swing: 0.24, reach: 0.020),
    Pose.sleeping: (breath: 0.16, depth: 0.026, swing: 0.08, reach: 0.010),
    Pose.missingYou: (breath: 0.22, depth: 0.017, swing: 0.14, reach: 0.017),
    Pose.freeForCall: (breath: 0.30, depth: 0.016, swing: 0.22, reach: 0.018),
    Pose.busy: (breath: 0.32, depth: 0.013, swing: 0.17, reach: 0.010),
    Pose.inMeeting: (breath: 0.28, depth: 0.013, swing: 0.20, reach: 0.011),
    Pose.studying: (breath: 0.24, depth: 0.014, swing: 0.11, reach: 0.011),
    Pose.focusing: (breath: 0.22, depth: 0.013, swing: 0.08, reach: 0.007),
    Pose.onMyWay: (breath: 0.62, depth: 0.014, swing: 0.62, reach: 0.017),
    Pose.takingBreak: (breath: 0.22, depth: 0.018, swing: 0.13, reach: 0.014),
    Pose.eating: (breath: 0.30, depth: 0.017, swing: 0.24, reach: 0.016),
    Pose.gaming: (breath: 0.30, depth: 0.014, swing: 0.26, reach: 0.013),
    Pose.needHug: (breath: 0.30, depth: 0.017, swing: 0.32, reach: 0.021),
    Pose.heartHug: (breath: 0.30, depth: 0.019, swing: 0.30, reach: 0.023),
    Pose.phone: (breath: 0.25, depth: 0.014, swing: 0.11, reach: 0.010),
  };

  /// Where the feet are, from the top of the picture.
  static const feet = 0.94;

  Manner _now;
  Manner _wanted;

  /// No two people breathe alike.
  final double _pace;
  double _breath;
  double _swing;

  /// Above zero taller and slimmer, below zero shorter and wider, and how fast that changes.
  double _stretch = 0;
  double _speed = 0;

  /// From now on like this. It goes over softly, and with a small spring.
  set pose(Pose pose) {
    _wanted = manners[pose]!;
    spring();
  }

  /// Down a little and up again, as when someone is touched or changes how they sit.
  void spring() => _speed = -0.9;

  /// Still springing.
  bool get springs => _speed.abs() > 0.02 || _stretch.abs() > 0.002;

  /// Seconds that it has lived so far.
  double get age => _age;
  double _age = 0;

  void pass(double seconds) {
    _age += seconds;
    double near(double from, double to) => from + (to - from) * (1 - exp(-3 * seconds));
    _now = (
      breath: near(_now.breath, _wanted.breath),
      depth: near(_now.depth, _wanted.depth),
      swing: near(_now.swing, _wanted.swing),
      reach: near(_now.reach, _wanted.reach),
    );
    _breath = (_breath + 2 * pi * _now.breath * _pace * seconds) % (2 * pi);
    _swing = (_swing + 2 * pi * _now.swing * _pace * seconds) % (2 * pi);
    // Small steps keep the spring steady, however long the last frame took.
    for (var left = seconds; left > 0; left -= 0.004) {
      final step = min(left, 0.004);
      _speed += (-190 * _stretch - 11 * _speed) * step;
      _stretch += _speed * step;
    }
    notifyListeners();
  }

  /// How far a point of the picture has moved. All of it in parts of the picture's size, from its top left corner.
  Offset at(double x, double y) {
    final high = max(0.0, (feet - y) / feet);
    final aside = x - 0.5;
    final breath = (0.5 - 0.5 * cos(_breath)) * _now.depth;
    final chest = exp(-pow((high - 0.34) / 0.2, 2)) * min(1, high * 8); // widest when full of air
    final sway = _now.reach * sin(_swing - 0.9 * high) * pow(high, 1.6);
    return Offset(
      sway + aside * (breath * 1.4 * chest - _stretch * 0.7 * min(1, high * 3)),
      -(breath + _stretch) * high,
    );
  }
}

/// Draws a picture as if it were on soft cloth that follows a [Liveliness].
class LivelyPicture extends StatefulWidget {
  const LivelyPicture(this.image, {required this.life, this.details = const [], super.key});

  /// Copied, because whoever made it may let it go while this one still fades out.
  final ui.Image image;
  final Liveliness life;
  final List<Detail> details;

  @override
  State<LivelyPicture> createState() => _LivelyPictureState();
}

class _LivelyPictureState extends State<LivelyPicture> {
  late final _image = widget.image.clone();
  late final _since = widget.life.age;
  late final _cloth = ui.ImageShader(
    _image,
    TileMode.clamp,
    TileMode.clamp,
    Matrix4.identity().storage,
    filterQuality: FilterQuality.medium,
  );

  @override
  void dispose() {
    _cloth.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Cloth(
      _cloth,
      Size(_image.width.toDouble(), _image.height.toDouble()),
      widget.life,
      widget.details,
      since: _since,
    ),
    child: const SizedBox.expand(),
  );
}

class _Cloth extends CustomPainter {
  _Cloth(this.cloth, this.picture, this.life, this.details, {required this.since}) : super(repaint: life);

  final ui.ImageShader cloth;
  final Size picture;
  final Liveliness life;
  final List<Detail> details;

  /// How old it was when this picture appeared.
  final double since;

  static const _across = 26, _down = 26;
  static final _corners = Uint16List.fromList([
    for (var y = 0; y < _down; y++)
      for (var x = 0; x < _across; x++)
        for (final (dx, dy) in const [(0, 0), (1, 0), (0, 1), (1, 0), (1, 1), (0, 1)])
          (y + dy) * (_across + 1) + x + dx,
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    final shown = applyBoxFit(BoxFit.contain, picture, size).destination;
    final from = Offset((size.width - shown.width) / 2, (size.height - shown.height) / 2);
    final places = Float32List((_across + 1) * (_down + 1) * 2);
    final parts = Float32List(places.length);
    final time = life.age - since;
    var i = 0;
    for (var row = 0; row <= _down; row++) {
      for (var column = 0; column <= _across; column++) {
        final (x, y) = (column / _across, row / _down);
        var moved = life.at(x, y);
        for (final detail in details) {
          moved += detail.at(x, y, time);
        }
        places[i] = from.dx + (x + moved.dx) * shown.width;
        parts[i++] = x * picture.width;
        places[i] = from.dy + (y + moved.dy) * shown.height;
        parts[i++] = y * picture.height;
      }
    }
    final mesh = ui.Vertices.raw(VertexMode.triangles, places, textureCoordinates: parts, indices: _corners);
    canvas.drawVertices(mesh, BlendMode.srcOver, Paint()..shader = cloth);
    mesh.dispose();
  }

  @override
  bool shouldRepaint(_Cloth old) => old.cloth != cloth || old.life != life;
}

/// Lets time pass, as long as its page is in sight. Calm movement takes every second frame, which can't be seen and
/// spares the battery. A spring gets them all.
mixin Living<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  Duration _last = Duration.zero;
  Timer? _rest;
  late final Ticker _time = createTicker((now) {
    // After a pause it goes on from where it was, instead of jumping.
    passes(min((now - _last).inMicroseconds / 1e6, 0.05));
    _last = now;
    if (hurried || !_time.isActive) return;
    _time.muted = true;
    _rest = Timer(const Duration(milliseconds: 20), () {
      // A page that went out of sight in the meantime wakes up by itself later.
      if (mounted && TickerMode.getValuesNotifier(context).value.enabled) _time.muted = false;
    });
  });

  void passes(double seconds);

  /// Something quick is going on.
  bool get hurried;

  set living(bool on) {
    if (on == _time.isActive) return;
    _last = Duration.zero;
    on ? _time.start() : _time.stop();
  }

  /// At once, without waiting for the next calm frame.
  void hurry() {
    _rest?.cancel();
    if (TickerMode.getValuesNotifier(context).value.enabled) _time.muted = false;
  }

  @override
  void dispose() {
    _rest?.cancel();
    _time.dispose();
    super.dispose();
  }
}

/// A picture from the app's own files that lives like a character, where there is one of the two together. As a
/// background it has no size of its own.
class LivelyAsset extends ConsumerStatefulWidget {
  const LivelyAsset(this.name, {super.key});

  final String name;

  @override
  ConsumerState<LivelyAsset> createState() => _LivelyAssetState();
}

class _LivelyAssetState extends ConsumerState<LivelyAsset> with SingleTickerProviderStateMixin, Living {
  final _life = Liveliness(Pose.heartHug);
  late final _source = AssetImage(widget.name);
  ImageStream? _stream;
  late final _listener = ImageStreamListener((info, _) {
    if (!mounted) return info.dispose();
    setState(() {
      _image?.dispose();
      _image = info.image.clone();
    });
    info.dispose();
  });
  ui.Image? _image;

  @override
  void passes(double seconds) => _life.pass(seconds);

  @override
  bool get hurried => _life.springs;

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
    _image?.dispose();
    _life.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alive = ref.watch(livelyProvider) && !MediaQuery.disableAnimationsOf(context);
    if (alive && _stream == null) {
      _stream = _source.resolve(createLocalImageConfiguration(context))..addListener(_listener);
    }
    final image = _image;
    living = alive && image != null;
    return image != null && alive
        ? Listener(
            onPointerDown: (_) {
              _life.spring();
              hurry();
            },
            child: RepaintBoundary(child: LivelyPicture(image, life: _life)),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(image: _source, fit: BoxFit.contain),
            ),
            child: const SizedBox.expand(),
          );
  }
}

/// A small thing that springs at a touch, and sways gently while it matters.
class LivelyThing extends ConsumerStatefulWidget {
  const LivelyThing({required this.child, this.sways = false, super.key});

  final Widget child;
  final bool sways;

  @override
  ConsumerState<LivelyThing> createState() => _LivelyThingState();
}

class _LivelyThingState extends ConsumerState<LivelyThing> with SingleTickerProviderStateMixin, Living {
  final _place = ValueNotifier(Matrix4.identity());
  double _stretch = 0;
  double _speed = 0;
  double _age = 0;

  /// How much of the swaying there is. It comes and goes softly.
  double _much = 0;

  @override
  bool get hurried => _stretch.abs() > 0.002 || _speed.abs() > 0.02;

  @override
  void passes(double seconds) {
    for (var left = seconds; left > 0; left -= 0.004) {
      final step = min(left, 0.004);
      _speed += (-260 * _stretch - 11 * _speed) * step;
      _stretch += _speed * step;
    }
    _much += ((widget.sways ? 1 : 0) - _much) * (1 - exp(-4 * seconds));
    _age += seconds;
    if (!widget.sways && _much < 0.01 && !hurried) {
      _much = _stretch = _speed = 0;
      living = false;
    }
    _place.value = Matrix4.rotationZ(0.09 * _much * sin(2 * pi * 0.45 * _age))
      ..scaleByDouble(1 - 0.8 * _stretch, 1 + _stretch + 0.025 * _much * sin(2 * pi * 0.9 * _age), 1, 1);
  }

  @override
  void dispose() {
    super.dispose();
    _place.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(livelyProvider) || MediaQuery.disableAnimationsOf(context)) return widget.child;
    if (widget.sways) living = true;
    return Listener(
      onPointerDown: (_) {
        _speed = -2.6;
        living = true;
        hurry();
      },
      child: _Moved(_place, child: RepaintBoundary(child: widget.child)),
    );
  }
}

/// Paints its child somewhere else, around its middle. Nothing is built or laid out for it, and a screen reader is not
/// told of every step, as it would be with a [Transform].
class _Moved extends SingleChildRenderObjectWidget {
  const _Moved(this.place, {required super.child});

  final ValueNotifier<Matrix4> place;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMoved(place);

  @override
  void updateRenderObject(BuildContext context, _RenderMoved renderObject) => renderObject.place = place;
}

class _RenderMoved extends RenderProxyBox {
  _RenderMoved(this._place);

  ValueNotifier<Matrix4> _place;
  set place(ValueNotifier<Matrix4> next) {
    if (next == _place) return;
    if (attached) _place.removeListener(markNeedsPaint);
    _place = next;
    if (attached) _place.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _place.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _place.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  Matrix4 get _around {
    final middle = size.center(Offset.zero);
    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..multiply(_place.value)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_around);

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.pushTransform(needsCompositing, offset, _around, super.paint);
}
