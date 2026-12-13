// The luxury look (Nov 2026, the user approved a mock-up — "very luxury and
// premium"): pure black, warm ivory text, one accent — champagne gold — for
// what's on, thin type, brushed-metal hairline edges, the background clip
// shrunk to a picture strip that fades into the black.
part of 'main.dart';

/// Warm ivory: the clock and anything that reads.
const _ivory = Color(0xFFEDE6DA);

/// Labels and anything off.
const _muted = Color(0xFF8E877C);

/// The one accent: what's on, the room you're in, play.
const _gold = Color(0xFFC8A97E);

/// Thin display face for the time, temperatures and setpoints.
const _jost = 'Jost';

const _weekdaysFull = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _monthsFull = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Small letter-spaced capitals: every label on the luxury face.
TextStyle _caps(
  double size, {
  Color color = _muted,
  double spacing = 0.3,
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontSize: size,
  color: color,
  letterSpacing: size * spacing,
  fontWeight: weight,
  height: 1.2,
);

/// Gold, or its night-mode red.
Color _goldFor(bool night) => _hue(_gold, night);

/// A luxury card: near-black, with a 1 px edge that catches light like
/// brushed metal (brighter at the top, fading down). [lit] (gold when on)
/// warms the edge and the fill; [alert] turns the edge red.
class _LuxCard extends StatelessWidget {
  const _LuxCard({
    required this.child,
    required this.radius,
    this.width,
    this.height,
    this.lit,
    this.alert = false,
    this.padding = EdgeInsets.zero,
    this.glass = false,
  });

  /// Frosted glass (the door tablet's home page, over its full-screen
  /// clip — the user, Dec 2026: "a little transparent but readable"): the
  /// clip blurred behind a ~45% dark tint, edged in a hairline.
  final bool glass;

  final Widget child;
  final double radius;
  final double? width;
  final double? height;
  final Color? lit;
  final bool alert;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final lit = this.lit;
    final edge = alert
        ? [_red.withValues(alpha: 0.6), _red.withValues(alpha: 0.12)]
        : lit != null
        ? [lit.withValues(alpha: 0.62), lit.withValues(alpha: 0.1)]
        : [_ivory.withValues(alpha: 0.24), _ivory.withValues(alpha: 0.05)];
    if (glass && const bool.fromEnvironment('NO_BLUR')) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        width: width,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: Colors.black.withValues(alpha: 0.55),
        ),
        child: child,
      );
    }
    if (glass) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: width,
            height: height,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: lit == null
                  ? Colors.black.withValues(alpha: 0.45)
                  : Color.alphaBlend(
                      lit.withValues(alpha: 0.12),
                      Colors.black.withValues(alpha: 0.45),
                    ),
              border: Border.all(
                color: alert
                    ? _red.withValues(alpha: 0.6)
                    : lit != null
                    ? lit.withValues(alpha: 0.55)
                    : _ivory.withValues(alpha: 0.18),
              ),
            ),
            child: child,
          ),
        ),
      );
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: width,
      height: height,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: const Alignment(-0.3, -1),
          end: const Alignment(0.3, 1),
          colors: edge,
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - 1),
          gradient: LinearGradient(
            begin: const Alignment(-0.6, -1),
            end: const Alignment(0.6, 1),
            colors: [
              lit == null
                  ? const Color(0xFF060606)
                  : Color.alphaBlend(
                      lit.withValues(alpha: 0.10),
                      const Color(0xFF060504),
                    ),
              const Color(0xFF020202),
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// The small glowing dot on something that's on.
Widget _luxDot(Color color, double size) => Container(
  width: size,
  height: size,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: color,
    boxShadow: [BoxShadow(color: color, blurRadius: size * 1.6)],
  ),
);

/// The picture: the user's clip for the time and weather (sunny by day,
/// night after dark, rain whenever it rains; the forest on the home page),
/// fading into the black at top and bottom. Only the picture changes with
/// the weather — the rest of the screen stays black (the user asked).
/// Gone in standby, so the OLED is dark and nothing decodes. After dark
/// it's a still, in greyscale (the user asked, 10 Nov 2026).
class _LuxPicture extends StatelessWidget {
  const _LuxPicture({
    required this.clip,
    required this.standby,
    required this.night,
    required this.still,
    this.stops = const [0, 0.32, 0.66, 1],
    this.alphas = const [0, 1, 1, 0],
  });

  /// The fade down the picture: [alphas] at [stops].
  final List<double> stops;
  final List<double> alphas;

  final String clip;
  final bool standby;
  final bool night;
  final bool still;

  /// Greyscale: each channel becomes the pixel's luminance.
  static const _grey = ColorFilter.matrix([
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);

  @override
  Widget build(BuildContext context) {
    // Fill the strip it's given (the clip's FittedBox would otherwise
    // shrink to its aspect ratio under a loose width).
    return SizedBox.expand(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 1500),
        // Each child fills the strip (the default centres them loosely).
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: standby || const bool.fromEnvironment('NO_VIDEO')
            ? const SizedBox.expand(key: ValueKey('none'))
            : ShaderMask(
                key: ValueKey('$clip/$still'),
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    for (final a in alphas) Colors.black.withValues(alpha: a),
                  ],
                  stops: stops,
                ).createShader(r),
                child: Opacity(
                  opacity: night ? 0.45 : (still ? 0.7 : 0.8),
                  child: still
                      // A frame of the clip (assets/video/<clip>.jpg, made
                      // with ffmpeg beside the clip; gitignored like it).
                      ? ColorFiltered(
                          colorFilter: _grey,
                          child: Image.asset(
                            'assets/video/$clip.jpg',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (_, _, _) => const SizedBox.expand(),
                          ),
                        )
                      : _VideoSky(
                          asset: 'assets/video/$clip.mp4',
                          fallback: const SizedBox.expand(),
                        ),
                ),
              ),
      ),
    );
  }
}

/// The weather icon — Meteocons, animated, except in night mode (and
/// [still]) where it's the still SVG pulled towards the dashboard's red.
Widget _meteocon(Weather w, double size, bool night, {bool still = false}) {
  final name = const bool.fromEnvironment('FORCE_RAIN')
      ? 'rain'
      : const bool.fromEnvironment('FORCE_CLEAR')
      ? 'clear-${w.isDay ? 'day' : 'night'}'
      : w.icon;
  Widget icon = night || still
      ? SvgPicture.asset('assets/weather/$name.svg', width: size, height: size)
      : RepaintBoundary(
          child: Lottie.asset(
            'assets/weather/$name.json',
            width: size,
            height: size,
            fit: BoxFit.contain,
            frameRate: const FrameRate(24),
            errorBuilder: (_, _, _) => SvgPicture.asset(
              'assets/weather/$name.svg',
              width: size,
              height: size,
            ),
          ),
        );
  if (night) {
    icon = ColorFiltered(
      colorFilter: ColorFilter.mode(_hue(_white, true), BlendMode.modulate),
      child: icon,
    );
  }
  return icon;
}

/// A thin tappable icon (− / + / power) with a 44 pt target.
Widget _luxIcon(
  IconData icon,
  double size,
  Color color,
  VoidCallback? onTap, {
  double box = 44,
}) => GestureDetector(
  behavior: HitTestBehavior.opaque,
  onTap: onTap,
  child: SizedBox(
    width: box,
    height: box,
    child: Icon(icon, size: size, color: color, weight: 200),
  ),
);

// ── The door tablet: the iPad's layout (Dec 2026) ────────────────────────
// The tablet copies the iPad's luxury screen (ClockViewController,
// FaceView, Lux.m) at its point sizes times [k] (the short side / 768):
// a top bar across the screen, the clock column on the left with the
// picture filling it and the energy strip in its foot, the controls on the
// right, the room tabs across the foot.

/// The weather in a word, as the iPad's face has it ("MALÉ · SUNNY").
String _conditionWord(Weather w) {
  final c = w.code;
  if (const bool.fromEnvironment('FORCE_RAIN')) return 'RAIN';
  if (c >= 95) return 'STORM';
  if (c >= 85 || (c >= 71 && c <= 77)) return 'SNOW';
  if (c >= 61) return 'RAIN';
  if (c >= 51) return 'DRIZZLE';
  if (w.raining) return 'RAIN';
  if (c >= 45) return 'FOG';
  if (c == 3) return 'CLOUDY';
  if (c == 2) return 'PARTLY CLOUDY';
  return w.isDay ? 'SUNNY' : 'CLEAR';
}

/// The iPad's face (FaceView): the date, the time in Jost ExtraLight 142,
/// the hairline (carrying the next holiday), then icon · temperature |
/// MALÉ · SUNNY.
class _TabletFace extends StatelessWidget {
  const _TabletFace({
    required this.k,
    required this.now,
    required this.color,
    required this.night,
    required this.standby,
    required this.weather,
    required this.holiday,
    this.bright = false,
  });

  /// Over the home page's full-screen clip (the user, Dec 2026: "MALÉ ·
  /// RAIN is not readable"): the labels go ivory with a soft shadow, and
  /// the weather icon grows into the room under it.
  final bool bright;

  /// The weather icon's box: the iPad's 42, or 64 on the bright face.
  double get _icon => (bright ? 64 : 42) * k;

  final double k;
  final DateTime now;
  final Color color;
  final bool night, standby;
  final Weather? weather;
  final String? holiday;

  /// The face's height, as FaceView's: date, time, rule, weather rows.
  static double height(double k, {bool bright = false}) =>
      k * (15 * 1.21 + 4 + 146 + 2 + 11 * 1.21 + 18 + (bright ? 64 : 42));

  @override
  Widget build(BuildContext context) {
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    // Dimmed, the thin ivory is hard to read: the time goes red at night,
    // gold by day, in Jost Light (as the iPad, 10 Nov 2026).
    final time = standby
        ? (night ? const Color(0xFFFF4A3D) : const Color(0xFFE0BC85))
        : color;
    final w = weather;
    final label = bright ? _ivory.withValues(alpha: 0.9) : _muted;
    final shadow = bright
        ? [
            Shadow(
              color: Colors.black.withValues(alpha: 0.8),
              blurRadius: 8 * k,
            ),
          ]
        : null;
    Widget rule(double a, double b, double c) => Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _ivory.withValues(alpha: a),
            _ivory.withValues(alpha: b),
            _ivory.withValues(alpha: c),
          ],
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${_weekdaysFull[now.weekday - 1]} · ${now.day} '
                  '${_monthsFull[now.month - 1]}'
              .toUpperCase(),
          maxLines: 1,
          style: TextStyle(
            fontSize: 15 * k,
            fontWeight: FontWeight.w500,
            letterSpacing: 4 * k,
            height: 1.21,
            color: standby ? _ivory : label,
            shadows: shadow,
          ),
        ),
        SizedBox(height: 4 * k),
        SizedBox(
          height: 146 * k,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$hh:$mm',
                style: TextStyle(
                  fontFamily: _jost,
                  fontWeight: standby ? FontWeight.w300 : FontWeight.w200,
                  fontSize: 142 * k,
                  height: 1,
                  letterSpacing: 3 * k,
                  color: time,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 2 * k),
        SizedBox(
          height: 11 * 1.21 * k,
          child: Row(
            children: [
              Expanded(child: rule(0, 0.11, 0.22)),
              if (holiday != null) ...[
                SizedBox(width: 14 * k),
                Flexible(
                  flex: 4,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      holiday!.replaceAll('  ·  ', ' · '),
                      style: _caps(11 * k, color: _holidayRed, spacing: 0.32),
                    ),
                  ),
                ),
                SizedBox(width: 14 * k),
              ],
              Expanded(child: rule(0.22, 0.11, 0)),
            ],
          ),
        ),
        SizedBox(height: 18 * k),
        SizedBox(
          height: _icon,
          child: w == null
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _meteocon(w, _icon, night),
                    SizedBox(width: 16 * k),
                    Text(
                      '${w.temp}°',
                      style: TextStyle(
                        fontFamily: _jost,
                        fontWeight: FontWeight.w300,
                        fontSize: 32 * k,
                        height: 1,
                        color: color,
                        shadows: shadow,
                      ),
                    ),
                    SizedBox(width: 16 * k),
                    Container(
                      width: 1,
                      height: 22 * k,
                      color: const Color(0xFF2A2723),
                    ),
                    SizedBox(width: 16 * k),
                    Text(
                      'MALÉ · ${_conditionWord(w)}',
                      style: _caps(
                        (bright ? 12.5 : 11) * k,
                        color: label,
                        spacing: 0.27,
                        weight: bright ? FontWeight.w500 : FontWeight.w400,
                      ).copyWith(shadows: shadow),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// The iPad's energy strip (NCEnergyStrip), in the clock column's foot
/// while a room is open: ENERGY, the room's draw · ≈ MVR … THIS BILL, then
/// the bills' kWh a day as a gold line, the projection dashed on to a ring,
/// the months along the foot.
class _EnergyStrip extends StatelessWidget {
  const _EnergyStrip({
    required this.energy,
    required this.room,
    required this.k,
    required this.night,
  });

  final EnergyTracker energy;
  final int room;
  final double k;
  final bool night;

  static double height(double k) =>
      k * (12 * 1.21 + 8 + 64 + 4 + 9.5 * 1.21 + 6);

  @override
  Widget build(BuildContext context) {
    final e = energy;
    final rooms = e.roomWatts;
    final watts = e.draw == null
        ? null
        : rooms != null && room < rooms.length
        ? rooms[room]
        : null;
    final bill = e.enabled ? e.projectedMvr : null;
    final ivory = _ivory;
    final figures = TextStyle(
      fontSize: 12 * k,
      color: ivory,
      letterSpacing: 1.5 * k,
      height: 1.21,
    );
    return SizedBox(
      height: height(k),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('ENERGY', style: _caps(10.5 * k, spacing: 0.33)),
              const Spacer(),
              Text.rich(
                TextSpan(
                  style: figures,
                  children: [
                    TextSpan(text: watts == null ? '– W' : _kw(watts)),
                    if (bill != null) ...[
                      TextSpan(
                        text: ' · ',
                        style: figures.copyWith(color: _muted),
                      ),
                      TextSpan(text: '≈ MVR ${_mvr(bill)}'),
                      TextSpan(
                        text: ' THIS BILL',
                        style: figures.copyWith(color: _muted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8 * k),
          Expanded(
            child: CustomPaint(
              painter: _StripGraph(energy: e, k: k, gold: _goldFor(night)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StripGraph extends CustomPainter {
  _StripGraph({required this.energy, required this.k, required this.gold});
  final EnergyTracker energy;
  final double k;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final e = energy;
    final meter = e.meter;
    final now = DateTime.now();
    // date, kWh a day, projected
    final pts = <(DateTime, double, bool)>[
      for (final b in meter.bills) (b.date, b.perDay, false),
    ];
    final projected = e.draw != null && pts.isNotEmpty;
    if (projected) {
      final (_, end) = meter.periodOf(now);
      pts.add((
        end,
        meter.projectedKwh(now) / max(1, meter.periodDays(now)),
        true,
      ));
    }
    if (pts.length < 2) return;
    final w = size.width, gh = 64 * k;
    var lo = pts.map((p) => p.$2).reduce(min);
    var hi = pts.map((p) => p.$2).reduce(max);
    if (hi - lo < 1) {
      hi += 0.5;
      lo -= 0.5;
    }
    final top = gh * 0.18, bottom = gh * 0.66, floor = gh * 0.94;
    final x0 = w * 10 / 480, x1 = w * 455 / 480;
    final xy = [
      for (final (i, p) in pts.indexed)
        Offset(
          x0 + (x1 - x0) * i / (pts.length - 1),
          bottom - (p.$2 - lo) / (hi - lo) * (bottom - top),
        ),
    ];
    final nb = projected ? pts.length - 1 : pts.length;
    final line = Path()..moveTo(xy[0].dx, xy[0].dy);
    var prev = xy[0];
    for (var i = 1; i < nb; i++) {
      final pt = xy[i];
      final dx = (pt.dx - prev.dx) / 2;
      line.cubicTo(prev.dx + dx, prev.dy, pt.dx - dx, pt.dy, pt.dx, pt.dy);
      prev = pt;
    }
    if (nb > 1) {
      final fill = Path.from(line)
        ..lineTo(prev.dx, floor)
        ..lineTo(xy[0].dx, floor)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [gold.withValues(alpha: 0.22), gold.withValues(alpha: 0)],
          ).createShader(Rect.fromLTRB(0, top, w, floor)),
      );
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round
          ..color = gold,
      );
    }
    if (projected) {
      final at = xy.last;
      // Dashed 3 on, 4 off.
      final d = at - prev;
      final len = d.distance;
      final dash = Paint()
        ..strokeWidth = 1
        ..color = gold;
      for (var t = 0.0; t < len; t += 7) {
        final a = prev + d * (t / len);
        final b = prev + d * (min(t + 3, len) / len);
        canvas.drawLine(a, b, dash);
      }
      canvas.drawCircle(at, 4, Paint()..color = Colors.black);
      canvas.drawCircle(
        at,
        4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = gold,
      );
    }
    // The months along the foot, under their points.
    const short = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', //
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    for (final (i, p) in pts.indexed) {
      final label = p.$3
          ? 'NOW'
          : pts.length <= 8
          ? short[p.$1.month - 1]
          : short[p.$1.month - 1][0];
      final tp = TextPainter(
        text: TextSpan(text: label, style: _caps(9.5 * k, spacing: 0.26)),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (xy[i].dx - tp.width / 2).clamp(0.0, w - tp.width);
      tp.paint(canvas, Offset(x, gh + 4 * k));
    }
  }

  @override
  bool shouldRepaint(_StripGraph old) => true;
}

/// The door tablet's home page: the rooms as a 2×2 grid of suites in
/// place of the house render (the user, Dec 2026: "replace the 3d drawing
/// and figure a clever way to display those"). Each card reads what's on
/// in that room at a glance — its devices as glyphs lit gold when on, a
/// line saying what's running, and its draw now with a gold bar for its
/// share of the house's. A room with anything on catches the light at its
/// edge, so from across the hall you see which rooms are still going.
class _RoomGrid extends StatelessWidget {
  const _RoomGrid({
    required this.rooms,
    required this.energy,
    required this.width,
    required this.k,
    required this.night,
    required this.onOpen,
  });

  final List<Room> rooms;
  final EnergyTracker energy;
  final double width;
  final double k;
  final bool night;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final gap = 14 * k;
    final tile = (width - gap) / 2;
    final states = energy.roomStates;
    final watts = energy.roomWatts;
    final total = watts == null || watts.isEmpty
        ? 0.0
        : watts.reduce((a, b) => a + b);
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final (i, r) in rooms.indexed)
          _card(
            i,
            r,
            states != null && i < states.length ? states[i] : null,
            watts != null && i < watts.length ? watts[i] : null,
            total,
            tile,
          ),
      ],
    );
  }

  Widget _card(
    int i,
    Room r,
    RoomState? st,
    double? w,
    double total,
    double tile,
  ) {
    final gold = _goldFor(night);
    final fans = r.switches.where((s) => s.isFan).length;
    // Bulbs and the wall-switch lights, as the room's summary counts them.
    final lights = r.lights.length + r.switches.length - fans;
    final screens = r.tvs.length + r.boxes.length;
    final busy = st != null && !st.quiet;
    final line = st == null
        ? r.summary.toUpperCase()
        : [
            if (st.lightsOn > 0) '${st.lightsOn} OF $lights LIGHTS ON',
            if (st.cooling > 0) 'COOLING',
            if (st.screensOn > 0) 'TV ON',
          ].join('  ·  ');
    Widget glyph(Object icon, int count, bool on) => Padding(
      padding: EdgeInsets.only(right: 14 * k),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon is IconData
              ? _aliveGlyph(
                  icon,
                  Icon(
                    icon,
                    size: 17 * k,
                    color: on ? gold : _muted.withValues(alpha: 0.7),
                  ),
                  gold,
                  17 * k,
                  on,
                )
              : HugeIcon(
                  icon: icon as List<List<dynamic>>,
                  size: 17 * k,
                  color: on ? gold : _muted.withValues(alpha: 0.7),
                  strokeWidth: 1.4,
                ),
          if (count > 1) ...[
            SizedBox(width: 4 * k),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 11 * k,
                color: on ? gold : _muted,
                height: 1,
              ),
            ),
          ],
        ],
      ),
    );
    final share = w == null || total <= 0 ? 0.0 : (w / total).clamp(0.0, 1.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onOpen(i),
      child: _LuxCard(
        glass: true,
        width: tile,
        height: 150 * k,
        radius: 22 * k,
        lit: busy ? gold : null,
        padding: EdgeInsets.fromLTRB(20 * k, 16 * k, 20 * k, 14 * k),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  (i + 1).toString().padLeft(2, '0'),
                  style: _caps(10.5 * k, color: gold, spacing: 0.3),
                ),
                const Spacer(),
                if (r.pin != null)
                  Icon(Icons.lock_outline_rounded, size: 14 * k, color: _muted),
              ],
            ),
            SizedBox(height: 4 * k),
            Text(
              r.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: _jost,
                fontWeight: FontWeight.w300,
                fontSize: 26 * k,
                height: 1.15,
                color: _ivory,
              ),
            ),
            SizedBox(height: 4 * k),
            Text(
              line.isEmpty ? 'ALL OFF' : line,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _caps(9.5 * k, color: busy ? gold : _muted, spacing: 0.26),
            ),
            const Spacer(),
            Row(
              children: [
                if (lights > 0)
                  glyph(
                    Icons.lightbulb_outline_rounded,
                    lights,
                    (st?.lightsOn ?? 0) > 0,
                  ),
                if (r.acs.isNotEmpty)
                  glyph(
                    Icons.ac_unit_rounded,
                    r.acs.length,
                    (st?.cooling ?? 0) > 0,
                  ),
                if (screens > 0)
                  glyph(Icons.tv_rounded, screens, (st?.screensOn ?? 0) > 0),
                if (fans > 0) glyph(HugeIcons.strokeRoundedFan01, fans, false),
                const Spacer(),
                Text(
                  w == null ? '–' : _kw(w),
                  style: TextStyle(
                    fontFamily: _jost,
                    fontWeight: FontWeight.w300,
                    fontSize: 18 * k,
                    height: 1,
                    color: busy ? _ivory : _muted,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8 * k),
            // Its share of the house's draw now.
            ClipRRect(
              borderRadius: BorderRadius.circular(1),
              child: Stack(
                children: [
                  Container(height: 2, color: _ivory.withValues(alpha: 0.08)),
                  FractionallySizedBox(
                    widthFactor: share,
                    child: Container(height: 2, color: gold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Live touches (door tablet, 13 Dec 2026). The user liked a web dashboard's
// moving elements ("Signal Matrix") and asked for "a little moving elements"
// on the lights and ACs, the screensaver too — not a copy of the page. Each
// one is a CustomPaint driven straight by its own looping controller, in a
// RepaintBoundary, so nothing rebuilds while it moves.

/// A looping animation of [period] handed to [painter]; muted with the
/// rest by TickerMode (the dashboard under the screensaver).
class _Loop extends StatefulWidget {
  const _Loop({
    required this.period,
    required this.painter,
    required this.size,
    this.child,
  });

  final Duration period;
  final CustomPainter Function(Animation<double> t) painter;
  final Size size;
  final Widget? child;

  @override
  State<_Loop> createState() => _LoopState();
}

class _LoopState extends State<_Loop> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: widget.period,
  )..repeat();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: widget.size,
      painter: widget.painter(_t),
      child: widget.child,
    ),
  );
}

/// The "live" dot: a breathing core and rings running outwards, the
/// signal going out. [size] is the core's diameter; the rings need about
/// 3× that around it (they paint outside the box).
Widget _livePulse(Color color, double size) => _Loop(
  period: const Duration(milliseconds: 5400),
  size: Size.square(size),
  painter: (t) => _PulsePainter(t, color),
);

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.t, this.color) : super(repaint: t);
  final Animation<double> t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    // Three rings a third of the loop apart, 0.9r → 3r, fading out.
    for (var i = 0; i < 3; i++) {
      final p = (t.value + i / 3) % 1;
      final e = Curves.easeOut.transform(p);
      canvas.drawCircle(
        c,
        r * (0.9 + 2.1 * e),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(0.8, r * 0.22)
          ..color = color.withValues(alpha: 0.5 * (1 - p)),
      );
    }
    // The core breathes twice a loop.
    final b = 0.5 - 0.5 * cos(t.value * 4 * pi);
    canvas.drawCircle(
      c,
      r * 1.8,
      Paint()
        ..color = color.withValues(alpha: 0.18 + 0.2 * b)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 1.2),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()..color = color.withValues(alpha: 0.6 + 0.4 * b),
    );
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.color != color || old.t != t;
}

/// A soft glow breathing behind a lit light's bulb, its strength following
/// the level ([level] 0–1).
Widget _bulbGlow(Color color, double size, double level, Widget child) => _Loop(
  period: const Duration(milliseconds: 4400),
  size: Size.square(size),
  painter: (t) => _GlowPainter(t, color, level),
  child: child,
);

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.t, this.color, this.level) : super(repaint: t);
  final Animation<double> t;
  final Color color;
  final double level;

  @override
  void paint(Canvas canvas, Size size) {
    final b = 0.5 - 0.5 * cos(t.value * 2 * pi);
    final c = size.center(Offset.zero);
    final r = size.width * (0.75 + 0.12 * b);
    final a = (0.16 + 0.22 * level) * (0.7 + 0.3 * b);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: a),
            color.withValues(alpha: a * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      old.color != color || old.level != level || old.t != t;
}

/// Air leaving a running AC: three thin waves drifting along, fainter at
/// each end. Fills its box; put it behind the row.
Widget _airflow(Color color) => _Loop(
  period: const Duration(seconds: 6),
  size: Size.infinite,
  painter: (t) => _AirPainter(t, color),
);

class _AirPainter extends CustomPainter {
  _AirPainter(this.t, this.color) : super(repaint: t);
  final Animation<double> t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    const waves = [
      (y: 0.34, amp: 0.07, len: 0.42, a: 0.32, speed: 1),
      (y: 0.55, amp: 0.09, len: 0.55, a: 0.22, speed: 2),
      (y: 0.74, amp: 0.06, len: 0.36, a: 0.16, speed: 1),
    ];
    for (final v in waves) {
      final phase = t.value * 2 * pi * v.speed;
      final path = Path();
      for (var x = 0.0; x <= w; x += 4) {
        final y = h * v.y + h * v.amp * sin(x / (w * v.len) * 2 * pi - phase);
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              color.withValues(alpha: 0),
              color.withValues(alpha: v.a),
              color.withValues(alpha: v.a),
              color.withValues(alpha: 0),
            ],
            stops: const [0, 0.3, 0.7, 1],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_AirPainter old) => old.color != color || old.t != t;
}

/// A slow turn — a running AC's snowflake (one turn in [seconds]).
Widget _spin(Widget child, {int seconds = 14}) =>
    _Turn(seconds: seconds, child: child);

class _Turn extends StatefulWidget {
  const _Turn({required this.seconds, required this.child});
  final int seconds;
  final Widget child;
  @override
  State<_Turn> createState() => _TurnState();
}

class _TurnState extends State<_Turn> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
  )..repeat();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: RotationTransition(turns: _t, child: widget.child),
  );
}

/// A soft breath in brightness — a screen that's on.
Widget _breathe(Widget child) => _Breathe(child: child);

class _Breathe extends StatefulWidget {
  const _Breathe({required this.child});
  final Widget child;
  @override
  State<_Breathe> createState() => _BreatheState();
}

class _BreatheState extends State<_Breathe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat(reverse: true);
  late final Animation<double> _o = Tween(
    begin: 0.5,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _t, curve: Curves.easeInOut));

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: FadeTransition(opacity: _o, child: widget.child),
  );
}

/// The door tablet's live touch for a device glyph that's on: a bulb
/// glows, a snowflake turns, a screen breathes. Off, or off the tablet,
/// it's the glyph as it was.
Widget _aliveGlyph(
  IconData icon,
  Widget glyph,
  Color color,
  double size,
  bool on,
) {
  if (!on || !_tablet) return glyph;
  if (icon == Icons.ac_unit_rounded) return _spin(glyph);
  if (icon == Icons.tv_rounded) return _breathe(glyph);
  if (icon == Icons.lightbulb_outline_rounded ||
      icon == Icons.lightbulb_rounded) {
    return _bulbGlow(color, size, 1, glyph);
  }
  return glyph;
}
