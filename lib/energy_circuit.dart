import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

/// [art] names the rendered set in assets/circuit/ (one per background
/// clip), [metal] is its metal's tone for what's drawn in code (the
/// traces), [light] the current they carry, and [key] the screen direction
/// toward the scene's light — the same as the renders', so the traces'
/// bright edge faces the same way as the wheels'.
typedef CircuitFinish = ({String art, Color metal, Color light, Offset key});

// Each background gets the metal that belongs in it (26 Dec 2026, the user:
// "make the cogwheels photorealistic and match the backgrounds wisely"):
// brass under the forest's sun, grey silver under rain, gunmetal in the
// storm, bronze by the night's horizon glow — all of it aged ("it shouldnt
// look new give it the same patina"), never shiny. The renders take
// their light and reflections from the clip's own colours (tool/dial/).
CircuitFinish circuitFinish(String clip) => switch (clip) {
  'sunny' => (
    art: 'sunny',
    metal: const Color(0xff9c8346),
    light: const Color(0xffffc457),
    key: const Offset(-0.59, -0.81),
  ),
  'rainy' => (
    art: 'rainy',
    metal: const Color(0xff828d93),
    light: const Color(0xffabf5ff),
    key: const Offset(-0.32, -0.95),
  ),
  'storm' => (
    art: 'storm',
    metal: const Color(0xff5d6771),
    light: const Color(0xff55afff),
    key: const Offset(0.62, -0.78),
  ),
  _ => (
    art: 'night',
    metal: const Color(0xffa07845),
    light: const Color(0xffffcc83),
    key: const Offset(-0.97, 0.23),
  ),
};

/// One of the movement's wheels: a sheet of frames, [step] radians apart,
/// photographed turning under fixed light. Its teeth and spokes repeat
/// every [frames] * [step], so the nearest frame plus a turn of under a
/// degree or so shows any angle while the light and the patina's shading
/// stay put. [at] is its arbor from the dial's centre, [half] half a cell.
class DialWheel {
  const DialWheel(this.at, this.half, this.frames, this.step);
  final Offset at;
  final double half, step;
  final int frames;
}

/// The photographic dial, `assets/circuit/<art>_<part>.webp`, back to front:
/// base (the outer wire and hour marks), four wheels, the open frame with
/// its jewels and the studs' links, and the centre wheel over them.
/// tool/dial/ makes them, from the picture the user asked it to look like.
class DialArt {
  DialArt(this.parts);
  final Map<String, ui.Image> parts;

  static const columns = 6, still = ['base', 'frame'], halfSpan = 140.0;
  static const wheels = {
    'A2': DialWheel(Offset(28, -3), 52, 30, pi / 90),
    'A1': DialWheel(Offset(-7.5, -5), 61, 30, pi / 90),
    'C': DialWheel(Offset(3, 75), 26, 6, 2 * pi / 28 / 6),
    'B': DialWheel(Offset(-46, 48), 38, 30, pi / 90),
    'centre': DialWheel(Offset.zero, 53, 6, pi / 180),
  };

  static final _cache = <String, Future<DialArt?>>{};

  static Future<DialArt?> load(String art) => _cache.putIfAbsent(art, () async {
    Future<ui.Image> image(String part) async {
      final data = await rootBundle.load('assets/circuit/${art}_$part.webp');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      return (await codec.getNextFrame()).image;
    }

    try {
      final names = [...still, ...wheels.keys];
      final images = await Future.wait([for (final n in names) image(n)]);
      // Only the clip on screen stays in memory (~19 MB a set).
      _cache.removeWhere((key, _) => key != art);
      return DialArt(Map.fromIterables(names, images));
    } catch (_) {
      _cache.remove(art);
      return null; // No renders: the hand-drawn dial stays.
    }
  });
}

/// Anchor the traces to the centres of three equal counters, in display order.
class EnergyCircuit extends StatefulWidget {
  const EnergyCircuit({
    super.key,
    required this.finish,
    required this.lights,
    required this.cooling,
    required this.screens,
    required this.watts,
  });

  final CircuitFinish finish;
  final bool lights, cooling, screens;
  final double watts;
  bool get powered => lights || cooling || screens;

  @override
  State<EnergyCircuit> createState() => _EnergyCircuitState();
}

class _EnergyCircuitState extends State<EnergyCircuit>
    with SingleTickerProviderStateMixin {
  final _phase = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _previous = Duration.zero;
  bool _animate = false;
  DialArt? _art;
  String? _artName;

  void _loadArt() {
    final name = widget.finish.art;
    if (name == _artName) return;
    _artName = name;
    DialArt.load(name).then((art) {
      if (mounted && _artName == name) setState(() => _art = art);
    });
  }

  @override
  void initState() {
    super.initState();
    _loadArt();
  }

  void _tick(Duration elapsed) {
    final delta = (elapsed - _previous).inMicroseconds;
    if (delta < 32000) return;
    _previous = elapsed;
    // Integrate changes in load without jumping when the next poll arrives.
    final speed = 0.65 + 1.35 * (widget.watts / 2400).clamp(0, 1);
    _phase.value += min(delta, 80000) * speed / 1000000;
  }

  void _sync() {
    if (_animate && widget.powered) {
      if (!_ticker.isActive) {
        _previous = Duration.zero;
        _ticker.start();
      }
    } else {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    _sync();
  }

  @override
  void didUpdateWidget(EnergyCircuit oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadArt();
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _CircuitPainter(widget, _phase, _art),
      size: Size.infinite,
    ),
  );
}

class _CircuitPainter extends CustomPainter {
  _CircuitPainter(this.config, this.phase, this.art) : super(repaint: phase);
  final EnergyCircuit config;
  final ValueNotifier<double> phase;
  final DialArt? art;
  Color get light => config.finish.light;
  Color get metal => config.finish.metal;

  // Design coordinates are 400 by 550. The dial centre is (200, 410).
  static Path _trace(int side) {
    final x = 200.0 + side * 140;
    final path = Path()..moveTo(x, 0);
    if (side == 0) return path..lineTo(x, 304);
    return path
      ..lineTo(x, 62)
      ..relativeLineTo(-side * 55.0, 55)
      ..relativeLineTo(0, 64)
      ..relativeLineTo(-side * 49.0, 49)
      ..lineTo(200.0 + side * 36, 310);
  }

  static final _traces = [for (var i = -1; i <= 1; i++) _trace(i)];
  static final _metrics = [for (final p in _traces) p.computeMetrics().first];
  static final _ticks = _tickMarks();

  static Path _tickMarks() {
    final path = Path();
    for (var i = 0; i < 60; i++) {
      final v = Offset.fromDirection(i * pi / 30);
      final a = v * 119, b = v * (i % 5 == 0 ? 108 : 114);
      path
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
    return path;
  }

  static Path _wheel(int teeth, double radius) {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (var i = 0; i < teeth; i++) {
      for (final f in [0.0, 0.16, 0.48, 0.64]) {
        final v = Offset.fromDirection(
          (i + f - 0.32) * 2 * pi / teeth,
          radius + (f == 0 || f == 0.64 ? -2 : 2),
        );
        if (i == 0 && f == 0) {
          path.moveTo(v.dx, v.dy);
        } else {
          path.lineTo(v.dx, v.dy);
        }
      }
    }
    path.close();
    // Cut six windows between the spokes.
    for (var i = 0; i < 6; i++) {
      final a = i * pi / 3 + 0.11;
      final window = Path()
        ..arcTo(
          Rect.fromCircle(center: Offset.zero, radius: radius - 7),
          a,
          pi / 3 - 0.22,
          true,
        )
        ..arcTo(
          Rect.fromCircle(center: Offset.zero, radius: radius * 0.39),
          a + pi / 3 - 0.30,
          -pi / 3 + 0.38,
          false,
        )
        ..close();
      path.addPath(window, Offset.zero);
    }
    return path;
  }

  static final _sun = _wheel(32, 48);
  static final _planet = _wheel(16, 24);
  static final _bolt = Path()
    ..moveTo(6, -22)
    ..lineTo(-14, 3)
    ..lineTo(-2, 3)
    ..lineTo(-7, 22)
    ..lineTo(14, -5)
    ..lineTo(2, -5)
    ..close();

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round;

  void _glow(Canvas canvas, Offset at, double radius, Color color) {
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          at,
          radius,
          [
            color.withValues(alpha: 0.8),
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0),
          ],
          [0, 0.34, 1],
        ),
    );
  }

  /// A repeatable random number in [0, 1) for spark [a] of trace [b].
  static double _rand(int a, int b) {
    var h = (a * 374761393 + b * 668265263) & 0x7fffffff;
    h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff;
    return (h ^ (h >> 16)) % 100000 / 100000;
  }

  /// Where trace [index]'s current is at phase [p].
  static double _at(int index, double p) =>
      ((p / 3.6 + index * 0.33) % 1) * _metrics[index].length;

  Color get _dark => Color.lerp(metal, const Color(0xff000000), 0.62)!;
  Color get _bright => Color.lerp(metal, const Color(0xffffffff), 0.6)!;

  /// One metal track: a shadow cast away from the scene's light, the
  /// metal, and a bright edge on the side facing it (as the dial's
  /// renders are lit), so the traces read as the same metal as the dial.
  void _track(Canvas canvas, Path path, double width, double alpha) {
    final key = config.finish.key;
    canvas.save();
    canvas.translate(-key.dx * width * 0.55, -key.dy * width * 0.55);
    canvas.drawPath(
      path,
      _line(Color.fromRGBO(0, 0, 0, 0.55 * alpha), width + 1.2),
    );
    canvas.restore();
    canvas.drawPath(path, _line(_dark.withValues(alpha: alpha), width));
    canvas.drawPath(path, _line(metal.withValues(alpha: alpha), width * 0.62));
    canvas.save();
    canvas.translate(key.dx * width * 0.22, key.dy * width * 0.22);
    canvas.drawPath(
      path,
      _line(_bright.withValues(alpha: 0.9 * alpha), max(0.45, width * 0.2)),
    );
    canvas.restore();
  }

  void _pad(Canvas canvas, Offset at, double r, double alpha) {
    final key = config.finish.key;
    canvas.drawCircle(
      at - key * (r * 0.3),
      r + 0.8,
      Paint()..color = Color.fromRGBO(0, 0, 0, 0.5 * alpha),
    );
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..shader = ui.Gradient.linear(at + key * r, at - key * r, [
          _bright.withValues(alpha: alpha),
          _dark.withValues(alpha: alpha),
        ]),
    );
  }

  void _wire(Canvas canvas, int index, bool on) {
    final path = _traces[index], metric = _metrics[index];
    for (final side in [-1, 1]) {
      final end = metric.length * (side == 1 ? 0.72 : 0.53);
      canvas.save();
      canvas.translate(side * 9.0, 0);
      _track(canvas, metric.extractPath(22, end), 0.9, on ? 0.8 : 0.5);
      _pad(canvas, metric.getTangentForOffset(end)!.position, 2.2, 0.8);
      canvas.restore();
    }
    // A live trace glows faintly in the current's colour under the metal.
    if (on) {
      canvas.drawPath(
        path,
        _line(light.withValues(alpha: 0.28), 6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
      );
    }
    _track(canvas, path, 2.6, on ? 1 : 0.7);
    if (on) {
      canvas.drawPath(
        path,
        _line(
          Color.lerp(
            light,
            const Color(0xffffffff),
            0.25,
          )!.withValues(alpha: 0.75),
          0.9,
        ),
      );
    }
    final origin = metric.getTangentForOffset(0)!.position;
    _pad(canvas, origin, 4.8, 1);
    canvas.drawCircle(origin, 2, Paint()..color = const Color(0xff141516));
    if (!on) return;
    final p = phase.value;
    final distance = _at(index, p);
    for (var j = 0; j < 6; j++) {
      final end = distance - j * 7;
      if (end <= 0) break;
      canvas.drawPath(
        metric.extractPath(max(0, end - 7), end),
        _line(light.withValues(alpha: 1 - j / 6), 2.6 - j * 0.3),
      );
    }
    final head = metric.getTangentForOffset(distance)!.position;
    _sparks(canvas, index, p);
    // The head flickers a little, like an arc.
    final flick = _rand((p * 20).floor(), index + 11);
    _glow(canvas, head, 15 + 5 * flick, light);
    canvas.drawCircle(
      head,
      2.6 + 0.8 * flick,
      Paint()..color = const Color(0xfffffff5),
    );
  }

  /// The current sparks as it runs (the user asked): a few hot specks
  /// thrown off the head that arc down and fade, and now and then a tiny
  /// crackle of an arc jumping off it. All worked out from the phase, so
  /// nothing is kept between frames and they quicken with the load.
  void _sparks(Canvas canvas, int index, double p) {
    final metric = _metrics[index];
    const rate = 16.0, life = 0.5;
    final hot = Color.lerp(light, const Color(0xffffffff), 0.65)!;
    for (var j = ((p - life) * rate).floor(); j <= (p * rate).floor(); j++) {
      final born = j / rate, age = p - born;
      if (age < 0 || age > life || _rand(j, index) > 0.8) continue;
      final from = metric.getTangentForOffset(_at(index, born))!.position;
      final a = -pi / 2 + (_rand(j, index + 3) - 0.5) * 2.6;
      final speed = 30 + 34 * _rand(j, index + 5);
      final v = Offset.fromDirection(a, speed);
      final at = from + v * age + Offset(0, 55 * age * age);
      final dir = v + Offset(0, 110 * age);
      // Burning out: white-hot, then the current's colour, then gone.
      final left = 1 - age / life, unit = dir / max(1, dir.distance);
      canvas.drawCircle(
        at,
        2.4,
        Paint()
          ..color = light.withValues(alpha: 0.5 * left)
          ..blendMode = BlendMode.plus
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
      );
      canvas.drawLine(
        at - unit * (1 + 2.4 * left),
        at,
        _line(
            Color.lerp(light, hot, left)!.withValues(alpha: sqrt(left)),
            0.4 + 0.6 * left,
          )
          ..blendMode = BlendMode.plus
          ..strokeCap = StrokeCap.round,
      );
    }
    final c = (p * 12).floor();
    if (_rand(c, index + 21) < 0.5) {
      final head = metric.getTangentForOffset(_at(index, p))!.position;
      final a = _rand(c, index + 23) * 2 * pi;
      final reach = 7 + 8 * _rand(c, index + 25);
      final arc = Path()..moveTo(head.dx, head.dy);
      for (var k = 1; k <= 3; k++) {
        final along = Offset.fromDirection(a, reach * k / 3);
        final jitter = Offset.fromDirection(
          a + pi / 2,
          (_rand(c * 3 + k, index + 27) - 0.5) * 5,
        );
        final pt = head + along + (k < 3 ? jitter : Offset.zero);
        arc.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(
        arc,
        _line(light.withValues(alpha: 0.75), 3.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.drawPath(arc, _line(hot, 0.95));
    }
  }

  final _shaders = <double, ui.Shader>{};

  Paint _polished(double radius) {
    return Paint()
      ..shader = _shaders.putIfAbsent(
        radius,
        () => ui.Gradient.linear(
          Offset(-radius, -radius),
          Offset(radius, radius),
          [
            metal,
            Color.lerp(metal, const Color(0xffffffff), 0.82)!,
            metal,
            Color.lerp(metal, const Color(0xff050608), 0.68)!,
            metal,
            const Color(0xfffff8e4),
          ],
          [0, 0.22, 0.41, 0.63, 0.8, 1],
        ),
      );
  }

  void _gear(Canvas canvas, Path path, double radius, double angle) {
    canvas.save();
    canvas.rotate(angle);
    canvas.drawPath(path, _line(const Color(0xdd000000), 3));
    canvas.drawPath(path, _polished(radius));
    canvas.drawPath(path, _line(const Color(0x88fff5da), 0.65));
    canvas.drawCircle(
      Offset.zero,
      radius - 4,
      _line(const Color(0x99000000), 1),
    );
    canvas.drawCircle(Offset.zero, 7, _polished(7));
    canvas.drawCircle(Offset.zero, 3, Paint()..color = const Color(0xff21171b));
    canvas.restore();
  }

  final _image = Paint()
    ..filterQuality = FilterQuality.medium
    ..isAntiAlias = true;

  void _picture(Canvas canvas, ui.Image image) => canvas.drawImageRect(
    image,
    Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
    Rect.fromCircle(center: Offset.zero, radius: DialArt.halfSpan),
    _image,
  );

  /// Wheel [name] at [angle] (radians, clockwise): the frame nearest it,
  /// turned by what's left over.
  void _turn(Canvas canvas, DialArt art, String name, double angle) {
    final wheel = DialArt.wheels[name]!, sheet = art.parts[name]!;
    final local = angle % (wheel.step * wheel.frames);
    final nearest = (local / wheel.step).round(), k = nearest % wheel.frames;
    final cell = sheet.width / DialArt.columns;
    canvas.save();
    canvas.translate(wheel.at.dx, wheel.at.dy);
    canvas.rotate(local - nearest * wheel.step);
    canvas.drawImageRect(
      sheet,
      Rect.fromLTWH(
        (k % DialArt.columns) * cell,
        (k ~/ DialArt.columns) * cell,
        cell,
        cell,
      ),
      Rect.fromCircle(center: Offset.zero, radius: wheel.half),
      _image,
    );
    canvas.restore();
  }

  /// The bolt of the user's picture: tall, slim, leaning.
  static final _tallBolt = Path()
    ..addPolygon(const [
      Offset(11.3, -29.2),
      Offset(-13.2, 3),
      Offset(0.8, 3),
      Offset(-10.6, 28.7),
      Offset(14.8, -3),
      Offset(1.5, -3),
    ], true);

  /// Steel wheel C's angle when B's is [b]: its 28 teeth in the gaps of B's
  /// 42, whichever way B stands.
  static double _mesh(double b) {
    final way = (DialArt.wheels['C']!.at - DialArt.wheels['B']!.at).direction;
    return way + pi - pi / 28 + (way - b) * 42 / 28;
  }

  void _photographic(Canvas canvas, DialArt art, List<bool> active) {
    canvas.save();
    canvas.translate(200, 410);
    // Smoked glass: the picture shows through the open frame, dimmed.
    canvas.drawCircle(
      Offset.zero,
      124,
      Paint()..color = const Color(0x6e06070a),
    );
    canvas.drawCircle(
      Offset.zero,
      98,
      Paint()..color = const Color(0x5a06070a),
    );
    _picture(canvas, art.parts['base']!);
    canvas.restore();
    for (var i = 0; i < 3; i++) {
      _wire(canvas, i, active[i]);
    }
    canvas.translate(200, 410);
    final angle = phase.value * pi / 22;
    final b = -1.45 * angle;
    _turn(canvas, art, 'A2', 0.8 * angle + 0.3);
    _turn(canvas, art, 'A1', -0.55 * angle);
    _turn(canvas, art, 'C', _mesh(b));
    _turn(canvas, art, 'B', b);
    _picture(canvas, art.parts['frame']!);
    // The core's dark window, the wheels behind it only just showing.
    canvas.drawCircle(
      Offset.zero,
      36,
      Paint()..color = const Color(0xcd080606),
    );
    _turn(canvas, art, 'centre', angle);
    for (var i = 0; i < 3; i++) {
      if (!active[i]) continue;
      // The current lights the stud it arrives at.
      final stud = Offset.fromDirection(-pi / 2 + (i - 1) * 0.346, 106);
      _glow(canvas, stud, 14, light);
      canvas.drawCircle(
        stud,
        3.4,
        Paint()
          ..color = Color.lerp(light, const Color(0xffffffff), 0.35)!
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
    }
    if (config.powered) {
      for (final (width, alpha) in [(9.0, 0.5), (3.2, 0.7)]) {
        canvas.drawPath(
          _tallBolt,
          Paint()
            ..color = light.withValues(alpha: alpha)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, width),
        );
      }
    }
    canvas.drawPath(
      _tallBolt,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -29),
          const Offset(0, 29),
          config.powered
              ? [
                  Color.lerp(light, const Color(0xffffffff), 0.6)!,
                  Color.lerp(light, metal, 0.3)!,
                ]
              : [metal.withValues(alpha: 0.5), _dark],
        ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 550);
    final active = [config.lights, config.cooling, config.screens];
    final art = this.art;
    if (art != null) {
      _photographic(canvas, art, active);
      canvas.restore();
      return;
    }
    canvas.save();
    canvas.translate(200, 410);
    const centre = Offset.zero;
    canvas.drawCircle(centre, 124, Paint()..color = const Color(0xb0090b10));
    canvas.drawCircle(centre, 114, _line(const Color(0xaa08090b), 19));
    for (final r in [124.0, 104.0, 100.0]) {
      canvas.drawCircle(
        centre,
        r,
        _polished(r)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r == 104 ? 3 : 1.3,
      );
    }
    canvas.drawPath(
      _ticks,
      _polished(118)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.restore();
    for (var i = 0; i < 3; i++) {
      _wire(canvas, i, active[i]);
    }
    canvas.translate(200, 410);
    final angle = phase.value * pi / 18;
    for (var i = 0; i < 6; i++) {
      canvas.save();
      canvas.rotate(i * pi / 3);
      canvas.translate(72, 0);
      // The 16-tooth satellite meshes with the 32-tooth centre wheel.
      _gear(canvas, _planet, 24, pi / 16 - 2 * (angle - i * pi / 3));
      canvas.restore();
    }
    _gear(canvas, _sun, 48, angle);
    // Fixed bridges carry the outer axles. Their screws stay still.
    for (var i = 0; i < 6; i++) {
      canvas.save();
      canvas.rotate(i * pi / 3);
      final bridge = Path()
        ..moveTo(100, -10)
        ..quadraticBezierTo(96, -4, 72, -5)
        ..arcToPoint(
          const Offset(72, 5),
          radius: const Radius.circular(5),
          clockwise: false,
        )
        ..quadraticBezierTo(96, 4, 100, 10)
        ..close();
      canvas.drawPath(bridge, _line(const Color(0xbb000000), 2));
      canvas.drawPath(bridge, _polished(92));
      canvas.drawCircle(
        const Offset(72, 0),
        3.3,
        Paint()..color = const Color(0xff2c2022),
      );
      canvas.drawLine(
        const Offset(70, -1),
        const Offset(74, 1),
        _line(metal, 1),
      );
      canvas.restore();
    }
    for (var i = 0; i < 3; i++) {
      final joint = Offset.fromDirection(-pi / 2 + (i - 1) * 0.346, 106);
      canvas.drawCircle(joint, 6, _polished(106));
      canvas.drawCircle(
        joint,
        3,
        Paint()..color = active[i] ? light : const Color(0xff242328),
      );
      if (active[i]) _glow(canvas, joint, 11, light);
    }
    canvas.drawCircle(centre, 32, _polished(32));
    canvas.drawCircle(centre, 29, Paint()..color = const Color(0xff0b0e12));
    if (config.powered) _glow(canvas, centre, 39, light);
    canvas.drawPath(
      _bolt,
      Paint()
        ..color = config.powered
            ? Color.lerp(light, const Color(0xffffffff), 0.45)!
            : metal.withValues(alpha: 0.45),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CircuitPainter old) =>
      old.config.finish != config.finish ||
      old.config.lights != config.lights ||
      old.config.cooling != config.cooling ||
      old.config.screens != config.screens ||
      old.art != art ||
      old.phase != phase;
}
