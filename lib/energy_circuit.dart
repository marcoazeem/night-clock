import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The first colour is the metal, the second the light carried by the traces.
typedef CircuitFinish = ({Color metal, Color light});

CircuitFinish circuitFinish(String clip) => switch (clip) {
  'sunny' => (metal: const Color(0xffd58c45), light: const Color(0xffffc457)),
  'rainy' => (metal: const Color(0xffb9ccda), light: const Color(0xffabf5ff)),
  'storm' => (metal: const Color(0xff78899f), light: const Color(0xff55afff)),
  _ => (metal: const Color(0xffd7a35e), light: const Color(0xffffcc83)),
};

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
      painter: _CircuitPainter(widget, _phase),
      size: Size.infinite,
    ),
  );
}

class _CircuitPainter extends CustomPainter {
  _CircuitPainter(this.config, this.phase) : super(repaint: phase);
  final EnergyCircuit config;
  final ValueNotifier<double> phase;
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

  void _wire(Canvas canvas, int index, bool on) {
    final path = _traces[index], metric = _metrics[index];
    final tint = on ? light : metal;
    final fine = _line(tint.withValues(alpha: on ? 0.48 : 0.18), 0.85);
    for (final side in [-1, 1]) {
      final offset = Offset(side * 9.0, 0);
      final end = metric.length * (side == 1 ? 0.72 : 0.53);
      canvas.save();
      canvas.translate(offset.dx, 0);
      canvas.drawPath(metric.extractPath(22, end), fine);
      canvas.drawCircle(metric.getTangentForOffset(end)!.position, 2.6, fine);
      canvas.restore();
    }
    canvas.drawPath(path, _line(const Color(0x88000000), 3.8));
    canvas.drawPath(path, _line(tint.withValues(alpha: on ? 0.92 : 0.35), 1.5));
    final origin = metric.getTangentForOffset(0)!.position;
    canvas.drawCircle(origin, 4.5, Paint()..color = const Color(0xff141516));
    canvas.drawCircle(origin, 4.5, _line(tint, 1));
    if (!on) return;
    final distance = ((phase.value / 3.6 + index * 0.33) % 1) * metric.length;
    for (var j = 0; j < 6; j++) {
      final end = distance - j * 7;
      if (end <= 0) break;
      canvas.drawPath(
        metric.extractPath(max(0, end - 7), end),
        _line(light.withValues(alpha: 1 - j / 6), 3.2 - j * 0.3),
      );
    }
    final head = metric.getTangentForOffset(distance)!.position;
    _glow(canvas, head, 17, light);
    canvas.drawCircle(head, 3.2, Paint()..color = const Color(0xfffffff5));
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

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 550);
    final active = [config.lights, config.cooling, config.screens];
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
      old.phase != phase;
}
