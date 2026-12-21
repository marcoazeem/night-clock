part of 'main.dart';

class _MotionPanel extends StatelessWidget {
  const _MotionPanel({required this.monitor, required this.night});
  final MotionMonitor monitor;
  final bool night;

  String _time(DateTime date) => date.toLocal().toString().substring(11, 19);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 500;
      final pad = wide ? 24.0 : 16.0;
      final gap = wide ? 16.0 : 12.0;
      final radius = wide ? 24.0 : 20.0;
      final gold = _goldFor(night);
      final m = monitor;
      final text = TextStyle(color: _ivory, fontSize: wide ? 17 : 15);
      final caption = _caps(wide ? 11 : 10, spacing: 0.2);
      final number = TextStyle(
        fontFamily: _jost,
        color: _ivory,
        fontSize: wide ? 30 : 23,
        fontWeight: FontWeight.w300,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

      Widget metric(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: caption),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: number),
            ),
          ],
        ),
      );

      return ListenableBuilder(
        listenable: m,
        builder: (context, _) {
          final signal = m.signal;
          final status = !m.enabled
              ? 'Monitoring off'
              : !m.running
              ? 'Scheduled'
              : m.current == null
              ? 'Waiting for Wi-Fi'
              : m.limited
              ? 'Limited signal updates'
              : signal.threshold == null
              ? 'Calibrating · ${signal.readings.length}/30'
              : signal.active
              ? 'Possible movement'
              : 'Stable Wi-Fi';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LuxCard(
                radius: radius,
                lit: m.enabled ? gold : null,
                padding: EdgeInsets.all(pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.dark_mode_outlined,
                          size: wide ? 26 : 21,
                          color: m.enabled ? gold : _muted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '00:00 – 06:00  ·  DAILY',
                            style: _caps(
                              wide ? 12 : 10,
                              spacing: 0.14,
                              color: m.enabled ? gold : _muted,
                            ),
                          ),
                        ),
                        Semantics(
                          label: 'Night monitoring',
                          child: Switch(
                            value: m.enabled,
                            onChanged: m.toggle,
                            activeThumbColor: gold,
                            activeTrackColor: gold.withValues(alpha: 0.22),
                            inactiveThumbColor: _muted,
                            inactiveTrackColor: Colors.transparent,
                            trackOutlineColor: WidgetStatePropertyAll(
                              m.enabled ? gold : _muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      status,
                      style: number.copyWith(
                        fontSize: wide ? 40 : 28,
                        height: 1.2,
                      ),
                    ),
                    if (!m.running) ...[
                      const SizedBox(height: 8),
                      Text(
                        m.enabled
                            ? 'Monitoring starts at midnight.'
                            : 'Turn on monitoring to use the nightly schedule.',
                        style: text.copyWith(color: _muted),
                      ),
                    ],
                    if (m.running) ...[
                      SizedBox(height: pad),
                      Divider(height: 1, color: gold.withValues(alpha: 0.2)),
                      SizedBox(height: pad),
                      Row(
                        children: [
                          metric('SIGNAL', '${m.current ?? "—"} dBm'),
                          metric('THRESHOLD', '${signal.threshold ?? "—"} dB'),
                          metric(
                            'LAST CHANGE',
                            m.changed == null ? '—' : _time(m.changed!),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: gap),
              _LuxCard(
                radius: radius,
                padding: EdgeInsets.all(pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.history_rounded, size: 22, color: gold),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'RECENT ACTIVITY',
                            style: caption.copyWith(color: gold),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: gap),
                    if (m.events.isEmpty)
                      Text(
                        'No events recorded',
                        style: text.copyWith(color: _muted),
                      ),
                    for (final date in m.events)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            _luxDot(gold, 5),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text('Possible movement', style: text),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${date.day} ${_monthsFull[date.month - 1].substring(0, 3)}  ·  ${_time(date)}',
                              style: text.copyWith(
                                fontSize: wide ? 15 : 12,
                                color: _muted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: gap),
              Flex(
                direction: wide ? Axis.horizontal : Axis.vertical,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: wide
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    flex: wide ? 1 : 0,
                    child: Text(
                      'Wi-Fi interference can trigger events. Monitoring pauses when Night Clock is in the background.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: wide ? 14 : 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                  if (m.running)
                    Padding(
                      padding: EdgeInsets.only(left: wide ? gap : 0),
                      child: TextButton.icon(
                        onPressed: m.recalibrate,
                        style: TextButton.styleFrom(
                          foregroundColor: gold,
                          minimumSize: const Size(48, 48),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(
                          'RECALIBRATE',
                          style: caption.copyWith(color: gold),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
}
