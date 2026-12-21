// The door tablet's screensaver (the user, Dec 2026): untouched for two
// minutes, the tablet shows the weather's clip full screen with the time,
// the date, the weather (an animated Meteocon), what's on in the house as
// icon + number, and a quote that changes every half minute. The first
// touch ends it (and only ends it — it doesn't reach the button below).
part of 'main.dart';

/// A quote; [when] ties it to a clip ('storm' — drizzle's 'rainy' too —
/// 'night', 'sunny'), or any.
typedef _Quote = ({String text, String by, String? when});

const List<_Quote> _quotes = [
  (
    text: 'The ornament of a house is the friends who frequent it.',
    by: 'Ralph Waldo Emerson',
    when: null,
  ),
  (
    text:
        'Where we love is home — home that our feet may leave, but not our hearts.',
    by: 'Oliver Wendell Holmes Sr.',
    when: null,
  ),
  (
    text: 'There is nothing like staying at home for real comfort.',
    by: 'Jane Austen',
    when: null,
  ),
  (
    text: 'He is happiest, be he king or peasant, who finds peace in his home.',
    by: 'Johann Wolfgang von Goethe',
    when: null,
  ),
  (text: 'Home is where one starts from.', by: 'T. S. Eliot', when: null),
  (
    text: 'Adopt the pace of nature: her secret is patience.',
    by: 'Ralph Waldo Emerson',
    when: null,
  ),
  (
    text:
        'Look deep into nature, and then you will understand everything better.',
    by: 'Albert Einstein',
    when: null,
  ),
  (
    text:
        'The sea, once it casts its spell, holds one in its net of wonder forever.',
    by: 'Jacques Cousteau',
    when: null,
  ),
  (
    text: 'Not all those who wander are lost.',
    by: 'J. R. R. Tolkien',
    when: null,
  ),
  (
    text: 'The journey of a thousand miles begins with one step.',
    by: 'Lao Tzu',
    when: null,
  ),
  (
    text: 'Well done is better than well said.',
    by: 'Benjamin Franklin',
    when: null,
  ),
  (
    text: 'Act as if what you do makes a difference. It does.',
    by: 'William James',
    when: null,
  ),
  (text: 'The best way out is always through.', by: 'Robert Frost', when: null),
  (
    text:
        'Gratitude is not only the greatest of virtues, but the parent of all the others.',
    by: 'Cicero',
    when: null,
  ),
  (
    text: 'No act of kindness, no matter how small, is ever wasted.',
    by: 'Aesop',
    when: null,
  ),
  (
    text: 'Small deeds done are better than great deeds planned.',
    by: 'Peter Marshall',
    when: null,
  ),
  (
    text: 'Patience is bitter, but its fruit is sweet.',
    by: 'Jean-Jacques Rousseau',
    when: null,
  ),
  (
    text:
        'To be content with little is difficult; to be content with much, impossible.',
    by: 'Marie von Ebner-Eschenbach',
    when: null,
  ),
  (
    text:
        'The best time to plant a tree was twenty years ago. The second best time is now.',
    by: 'Chinese proverb',
    when: null,
  ),
  (
    text: 'Fall seven times, stand up eight.',
    by: 'Japanese proverb',
    when: null,
  ),
  (
    text: 'Smooth seas do not make skillful sailors.',
    by: 'African proverb',
    when: null,
  ),
  (
    text:
        'The more you praise and celebrate your life, the more there is in life to celebrate.',
    by: 'Oprah Winfrey',
    when: null,
  ),
  (
    text:
        'Wherever you go, no matter what the weather, always bring your own sunshine.',
    by: 'Anthony J. D’Angelo',
    when: 'sunny',
  ),
  (
    text:
        'The sun himself is weak when he first rises, and gathers strength and courage as the day gets on.',
    by: 'Charles Dickens',
    when: 'sunny',
  ),
  (
    text: 'Rain is grace; rain is the sky descending to the earth.',
    by: 'John Updike',
    when: 'storm',
  ),
  (
    text: 'Some people walk in the rain, others just get wet.',
    by: 'Roger Miller',
    when: 'storm',
  ),
  (
    text: 'The best thing one can do when it is raining is to let it rain.',
    by: 'Henry Wadsworth Longfellow',
    when: 'storm',
  ),
  (
    text: 'The night is more alive and more richly coloured than the day.',
    by: 'Vincent van Gogh',
    when: 'night',
  ),
  (
    text: 'However long the night, the dawn will break.',
    by: 'African proverb',
    when: 'night',
  ),
  (
    text: 'Peace — that was the other name for home.',
    by: 'Kathleen Norris',
    when: null,
  ),
  (
    text: 'The ache for home lives in all of us.',
    by: 'Maya Angelou',
    when: null,
  ),
  (
    text: 'Home is the nicest word there is.',
    by: 'Laura Ingalls Wilder',
    when: null,
  ),
  (text: 'There is no place like home.', by: 'L. Frank Baum', when: null),
  (text: 'Love begins at home.', by: 'Mother Teresa', when: null),
  (
    text:
        'A house is made of walls and beams; a home is built with love and dreams.',
    by: 'Proverb',
    when: null,
  ),
  (text: 'Many hands make light work.', by: 'English proverb', when: null),
  (text: 'Enough is as good as a feast.', by: 'English proverb', when: null),
  (text: 'Patience is the key to relief.', by: 'Arabic proverb', when: null),
  (text: 'Trust in God, but tie your camel.', by: 'Arabic proverb', when: null),
  (
    text: 'He who has health has hope; and he who has hope has everything.',
    by: 'Arabic proverb',
    when: null,
  ),
  (
    text:
        'A good laugh and a long sleep are the best cures in the doctor’s book.',
    by: 'Irish proverb',
    when: null,
  ),
  (
    text: 'Nothing is impossible to a willing heart.',
    by: 'John Heywood',
    when: null,
  ),
  (
    text: 'What we have once enjoyed we can never lose.',
    by: 'Helen Keller',
    when: null,
  ),
  (
    text:
        'Happiness is not something ready made. It comes from your own actions.',
    by: 'Dalai Lama',
    when: null,
  ),
  (
    text: 'Joy is the simplest form of gratitude.',
    by: 'Karl Barth',
    when: null,
  ),
  (
    text: 'Do what you can, with what you have, where you are.',
    by: 'Theodore Roosevelt',
    when: null,
  ),
  (
    text: 'Keep your eyes on the stars, and your feet on the ground.',
    by: 'Theodore Roosevelt',
    when: null,
  ),
  (
    text: 'The only way to do great work is to love what you do.',
    by: 'Steve Jobs',
    when: null,
  ),
  (
    text:
        'We are what we repeatedly do. Excellence, then, is not an act, but a habit.',
    by: 'Will Durant',
    when: null,
  ),
  (
    text: 'The best preparation for tomorrow is doing your best today.',
    by: 'H. Jackson Brown Jr.',
    when: null,
  ),
  (
    text: 'To travel hopefully is a better thing than to arrive.',
    by: 'Robert Louis Stevenson',
    when: null,
  ),
  (
    text: 'It is not the mountain we conquer, but ourselves.',
    by: 'Edmund Hillary',
    when: null,
  ),
  (
    text: 'Waste no more time arguing what a good man should be. Be one.',
    by: 'Marcus Aurelius',
    when: null,
  ),
  (
    text:
        'The happiness of your life depends upon the quality of your thoughts.',
    by: 'Marcus Aurelius',
    when: null,
  ),
  (
    text: 'We suffer more often in imagination than in reality.',
    by: 'Seneca',
    when: null,
  ),
  (text: 'While we wait for life, life passes.', by: 'Seneca', when: null),
  (
    text:
        'It is not that we have a short time to live, but that we waste a lot of it.',
    by: 'Seneca',
    when: null,
  ),
  (
    text: 'Nature does not hurry, yet everything is accomplished.',
    by: 'Lao Tzu',
    when: null,
  ),
  (
    text: 'In every walk with nature one receives far more than he seeks.',
    by: 'John Muir',
    when: null,
  ),
  (
    text: 'The cure for anything is salt water: sweat, tears or the sea.',
    by: 'Isak Dinesen',
    when: null,
  ),
  (
    text: 'The voice of the sea speaks to the soul.',
    by: 'Kate Chopin',
    when: null,
  ),
  (
    text: 'Live in the sunshine, swim the sea, drink the wild air.',
    by: 'Ralph Waldo Emerson',
    when: 'sunny',
  ),
  (
    text: 'Write it on your heart that every day is the best day in the year.',
    by: 'Ralph Waldo Emerson',
    when: 'sunny',
  ),
  (
    text:
        'Keep your face always toward the sunshine, and shadows will fall behind you.',
    by: 'Walt Whitman',
    when: 'sunny',
  ),
  (text: 'Let the rain kiss you.', by: 'Langston Hughes', when: 'storm'),
  (
    text: 'Into each life some rain must fall.',
    by: 'Henry Wadsworth Longfellow',
    when: 'storm',
  ),
  (
    text: 'The sound of the rain needs no translation.',
    by: 'Alan Watts',
    when: 'storm',
  ),
  (
    text: 'I have loved the stars too fondly to be fearful of the night.',
    by: 'Sarah Williams',
    when: 'night',
  ),
  (
    text: 'The darker the night, the brighter the stars.',
    by: 'Fyodor Dostoevsky',
    when: 'night',
  ),
  (
    text: 'Night is a world lit by itself.',
    by: 'Antonio Porchia',
    when: 'night',
  ),
  (text: 'Sleep is the best meditation.', by: 'Dalai Lama', when: 'night'),
];

class _Screensaver extends StatefulWidget {
  const _Screensaver({
    required this.now,
    required this.clip,
    required this.color,
    required this.night,
    required this.weather,
    required this.energy,
    required this.holiday,
  });

  final DateTime now;

  /// The weather's clip: 'storm', 'rainy' (drizzle), 'night' or 'sunny'.
  final String clip;

  /// The time's colour (ivory; slate in night mode).
  final Color color;
  final bool night;
  final Weather? weather;
  final EnergyTracker energy;
  final String? holiday;

  @override
  State<_Screensaver> createState() => _ScreensaverState();
}

class _ScreensaverState extends State<_Screensaver> {
  static const _every = Duration(seconds: 30);
  final _random = Random();
  late _Quote _quote = _next(null);
  Timer? _timer;

  /// A random quote for the weather (or for any), never the same twice in
  /// a row.
  _Quote _next(_Quote? last) {
    final pool = [
      for (final q in _quotes)
        if ((q.when == null ||
                q.when == widget.clip ||
                (q.when == 'storm' && widget.clip == 'rainy')) &&
            q != last)
          q,
    ];
    return pool[_random.nextInt(pool.length)];
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_every, (_) {
      if (mounted) setState(() => _quote = _next(_quote));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight;
        final k = min(w, h) / 768;
        final now = widget.now;
        final weather = widget.weather;
        final finish = circuitFinish(widget.clip);
        final accent = finish.light;
        final scale = min(k, w / 1100);
        final circuitWidth = 400 * scale;
        final right = 48 * scale;
        final shadow = [
          Shadow(
            color: Colors.black.withValues(alpha: 0.7),
            blurRadius: 12 * k,
          ),
        ];
        final hh = now.hour.toString().padLeft(2, '0');
        final mm = now.minute.toString().padLeft(2, '0');
        final e = widget.energy;

        // What's on in the house: icon + number, accent when any.
        Widget count(IconData icon, int? n) {
          final on = (n ?? 0) > 0;
          return _LuxCard(
            width: 120 * scale,
            height: 64 * scale,
            radius: 18 * scale,
            glass: true,
            lit: on ? accent : null,
            padding: EdgeInsets.symmetric(
              horizontal: 10 * scale,
              vertical: 12 * scale,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // On, the icon moves a little (the user asked): a bulb
                  // glows, a snowflake turns, a screen breathes.
                  _aliveGlyph(
                    icon,
                    Icon(
                      icon,
                      size: 26 * scale,
                      color: on ? accent : _ivory.withValues(alpha: 0.6),
                    ),
                    accent,
                    26 * scale,
                    on,
                  ),
                  SizedBox(width: 12 * scale),
                  Text(
                    n == null ? '–' : '$n',
                    style: TextStyle(
                      fontFamily: _jost,
                      fontWeight: FontWeight.w300,
                      fontSize: 30 * scale,
                      height: 1,
                      color: on ? _ivory : _ivory.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Colors.black)),
            Positioned.fill(
              child: _LuxPicture(
                clip: widget.clip,
                standby: false,
                night: widget.night,
                still: false,
                stops: const [0, 1],
                alphas: const [1, 1],
              ),
            ),
            // A wash: darker on the left, where the words are, and along
            // the foot, under the quote.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.55),
                      Colors.black.withValues(alpha: 0.15),
                      Colors.black.withValues(alpha: 0.3),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.45, 1],
                    colors: [
                      Colors.black.withValues(alpha: 0.2),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ),
            // The date, the time and the weather.
            Positioned(
              left: 64 * k,
              top: 52 * k,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_weekdaysFull[now.weekday - 1]} · ${now.day} '
                            '${_monthsFull[now.month - 1]}'
                        .toUpperCase(),
                    style: TextStyle(
                      fontSize: 17 * k,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 5 * k,
                      height: 1.2,
                      color: _ivory.withValues(alpha: 0.9),
                      shadows: shadow,
                    ),
                  ),
                  Text(
                    '$hh:$mm',
                    style: TextStyle(
                      fontFamily: _jost,
                      fontWeight: FontWeight.w200,
                      fontSize: 190 * k,
                      height: 1.05,
                      letterSpacing: 4 * k,
                      color: widget.color,
                      shadows: shadow,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (weather != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated always (the user asked) — even in
                        // night mode, unlike the face's red still.
                        _meteocon(weather, 84 * k, false),
                        SizedBox(width: 16 * k),
                        Text(
                          '${weather.temp}°',
                          style: TextStyle(
                            fontFamily: _jost,
                            fontWeight: FontWeight.w300,
                            fontSize: 44 * k,
                            height: 1,
                            color: _ivory,
                            shadows: shadow,
                          ),
                        ),
                        SizedBox(width: 18 * k),
                        Container(
                          width: 1,
                          height: 28 * k,
                          color: _ivory.withValues(alpha: 0.35),
                        ),
                        SizedBox(width: 18 * k),
                        Text(
                          'MALÉ · ${_conditionWord(weather)}',
                          style: _caps(
                            14 * k,
                            color: _ivory.withValues(alpha: 0.9),
                            spacing: 0.27,
                            weight: FontWeight.w500,
                          ).copyWith(shadows: shadow),
                        ),
                      ],
                    ),
                  if (widget.holiday != null) ...[
                    SizedBox(height: 10 * k),
                    Text(
                      widget.holiday!,
                      style: _caps(
                        12 * k,
                        color: _holidayRed,
                        spacing: 0.3,
                        weight: FontWeight.w500,
                      ).copyWith(shadows: shadow),
                    ),
                  ],
                ],
              ),
            ),
            // What's on: lights, ACs cooling, screens.
            Positioned(
              right: right,
              top: 124 * scale,
              width: circuitWidth,
              height: 550 * scale,
              child: EnergyCircuit(
                finish: finish,
                lights: (e.lightsOn ?? 0) > 0,
                cooling: (e.cooling ?? 0) > 0,
                screens: (e.screensOn ?? 0) > 0,
                watts:
                    (e.draw?.lights ?? 0) +
                    (e.draw?.acs ?? 0) +
                    (e.draw?.screens ?? 0),
              ),
            ),
            Positioned(
              right: right,
              top: 60 * scale,
              child: Row(
                children: [
                  count(Icons.lightbulb_outline_rounded, e.lightsOn),
                  SizedBox(width: 20 * scale),
                  count(Icons.ac_unit_rounded, e.cooling),
                  SizedBox(width: 20 * scale),
                  count(Icons.tv_rounded, e.screensOn),
                ],
              ),
            ),
            // The quote, crossfading every half minute.
            Positioned(
              left: 64 * k,
              right: right + circuitWidth + 16 * scale,
              bottom: 64 * k,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 1400),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.bottomLeft,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.06),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey(_quote),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '“',
                      // Inter's mark: Jost's reads as two slashes.
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 80 * k,
                        height: 0.7,
                        color: accent,
                      ),
                    ),
                    SizedBox(height: 10 * k),
                    Text(
                      _quote.text,
                      style: TextStyle(
                        fontFamily: _jost,
                        fontWeight: FontWeight.w300,
                        fontSize: 32 * scale,
                        height: 1.3,
                        color: _ivory,
                        shadows: shadow,
                      ),
                    ),
                    SizedBox(height: 16 * k),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 28 * k, height: 1, color: accent),
                        SizedBox(width: 12 * k),
                        Text(
                          _quote.by.toUpperCase(),
                          style: _caps(
                            12 * k,
                            color: accent,
                            spacing: 0.3,
                            weight: FontWeight.w500,
                          ).copyWith(shadows: shadow),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
