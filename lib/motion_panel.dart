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
                child: _NightReport(monitor: m, accent: gold, wide: wide),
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

class _NightReport extends StatefulWidget {
  const _NightReport({
    required this.monitor,
    required this.accent,
    required this.wide,
  });
  final MotionMonitor monitor;
  final Color accent;
  final bool wide;
  @override
  State<_NightReport> createState() => _NightReportState();
}

class _NightReportState extends State<_NightReport> {
  DateTime? _selected;
  @override
  Widget build(BuildContext context) {
    final m = widget.monitor;
    final now = m.now();
    final dates = [
      for (int i = 7; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];
    final selected = dates.contains(_selected) ? _selected! : dates.last;
    final report = m.history.days[selected];
    final gold = widget.accent;
    final wide = widget.wide;
    final label = _caps(wide ? 11 : 10, spacing: 0.16, color: gold);
    final body = TextStyle(
      fontSize: wide ? 16 : 14,
      color: _ivory,
      height: 1.4,
    );
    final muted = body.copyWith(color: _muted, fontSize: wide ? 14 : 12);
    final value = TextStyle(
      fontFamily: _jost,
      fontWeight: FontWeight.w300,
      fontSize: wide ? 25 : 20,
      color: _ivory,
    );
    final title =
        '${_weekdaysFull[selected.weekday - 1]}, ${selected.day} ${_monthsFull[selected.month - 1]}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_month_outlined, size: 21, color: gold),
            const SizedBox(width: 10),
            Text('NIGHTLY REPORT', style: label),
            if (wide) ...[const Spacer(), Text('00:00 – 06:00', style: muted)],
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final date in dates)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: date == selected,
                  label:
                      'Report for ${date.day} ${_monthsFull[date.month - 1]}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(
                      () => _selected = date == dates.last ? null : date,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: date == selected
                            ? gold.withValues(alpha: 0.12)
                            : null,
                      ),
                      child: Column(
                        children: [
                          Text(
                            _weekdaysFull[date.weekday - 1]
                                .substring(0, wide ? 3 : 1)
                                .toUpperCase(),
                            style: label.copyWith(
                              color: date == selected ? gold : _muted,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${date.day}',
                            style: body.copyWith(
                              color: date == selected ? gold : _ivory,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${m.history.days[date]?.count ?? "–"}',
                              style: value.copyWith(
                                color: m.history.days.containsKey(date)
                                    ? gold
                                    : _muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Events per night   ·   –  No data', style: muted),
        Divider(height: 32, color: _ivory.withValues(alpha: 0.12)),
        Text(title, style: body),
        const SizedBox(height: 6),
        if (report == null)
          Text('No monitoring data for this night.', style: muted)
        else ...[
          Text(
            '${report.count} ${report.count == 1 ? "event" : "events"}   ·   Peak change ${report.peak} dB',
            style: body.copyWith(color: gold),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var hour = 0; hour < 6; hour++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '0$hour:00',
                        style: muted.copyWith(fontSize: wide ? 13 : 10),
                      ),
                      Text(
                        '${report.observed[hour] ? report.hourly[hour] : "–"}',
                        style: value.copyWith(
                          color: report.hourly[hour] > 0 ? gold : _muted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${report.samples} readings after calibration${report.limitedSamples == 0 ? "" : " · ${report.limitedSamples} with limited updates"}',
            style: muted,
          ),
          if (report.recent.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('RECENT ACTIVITY', style: label),
            const SizedBox(height: 8),
            for (final date in report.recent)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    _luxDot(gold, 5),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Possible movement', style: body)),
                    Text(date.toString().substring(11, 19), style: muted),
                  ],
                ),
              ),
          ],
        ],
        if (m.history.saveFailed)
          Text('Could not save reports on this device.', style: body),
      ],
    );
  }
}
