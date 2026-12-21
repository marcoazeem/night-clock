import 'dart:math';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_clock/main.dart';
import 'package:night_clock/motion.dart';
import 'package:night_clock/motion_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Mac replay matches the four rising edges', () {
    final samples = <int>[
      60,
      59,
      61,
      60,
      58,
      59,
      60,
      60,
      60,
      59,
      61,
      58,
      59,
      59,
      58,
      58,
      58,
      58,
      59,
      60,
      58,
      59,
      59,
      59,
      60,
      57,
      60,
      58,
      59,
      61,
      58,
      58,
      59,
      59,
      58,
      59,
      59,
      58,
      59,
      59,
      59,
      59,
      60,
      58,
      57,
      58,
      58,
      58,
      58,
      60,
      59,
      60,
      57,
      52,
      55,
      54,
      57,
      60,
      59,
      56,
      56,
      57,
      57,
      55,
      54,
      53,
      53,
      53,
      47,
      45,
      46,
      45,
      47,
      41,
      37,
      31,
      33,
      31,
      32,
      39,
      39,
      41,
      43,
      42,
      45,
      54,
      54,
      48,
      50,
      45,
    ];
    final signal = MotionSignal();
    final events = <int>[];
    var peak = 0;
    for (final (i, v) in samples.indexed) {
      if (signal.feed(-v)) events.add(i - 30);
      peak = max(peak, signal.range);
    }
    expect(signal.threshold, 7);
    expect(peak, 16);
    expect(events, [23, 38, 44, 55]);
  });
  testWidgets('local schedule, sustained change, dropout and resume', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final day = DateTime(2026, 12, 21);
    var date = DateTime(2026, 12, 20, 23, 59);
    final monitor = MotionMonitor(now: () => date);
    var value = -60;
    var calls = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      MotionMonitor.channel,
      (call) async {
        if (call.method == 'supported') return true;
        calls++;
        return value;
      },
    );
    await monitor.initialize();
    monitor.visible(true);
    expect(monitor.running, false);
    date = DateTime(2026, 12, 21);
    monitor.sync();
    await tester.pump(const Duration(seconds: 16));
    expect(monitor.signal.threshold, 4);
    expect(monitor.history.days[day]!.recent, isEmpty);
    value = -52;
    await tester.pump(const Duration(seconds: 4));
    expect(monitor.history.days[day]!.recent, hasLength(1));
    value = -127;
    await tester.pump(const Duration(seconds: 1));
    expect(monitor.current, isNull);
    value = -70;
    await tester.pump(const Duration(seconds: 1));
    expect(monitor.signal.threshold, isNull);
    expect(monitor.history.days[day]!.recent, hasLength(1));
    monitor.visible(false);
    final stopped = calls;
    await tester.pump(const Duration(seconds: 1));
    expect(calls, stopped);
    date = DateTime(2026, 12, 21, 5, 59, 59);
    monitor.visible(true);
    expect(monitor.signal.readings, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    expect(calls, stopped + 1);
    date = DateTime(2026, 12, 21, 6);
    await tester.pump(const Duration(seconds: 1));
    expect(calls, stopped + 1);
    expect(monitor.running, false);
    monitor.dispose();
  });
  for (final size in [const Size(1280, 800), const Size(390, 844)]) {
    testWidgets('motion navigation $size', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final today = DateTime.now();
      final previous = DateTime(today.year, today.month, today.day - 1, 2, 15);
      final history = MotionHistory();
      await history.load(today);
      history.record(previous, range: 13, event: true, limited: false);
      await history.flush();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MotionMonitor.channel,
        (call) async => call.method == 'supported' ? true : -60,
      );
      await tester.pumpWidget(const NightClockApp(connectDevices: false));
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      await tester.tap(find.text('MOTION DETECTED'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      if (const String.fromEnvironment('DOOR_PIN').isNotEmpty) {
        expect(find.byType(PinPad), findsOneWidget);
        tester.widget<PinPad>(find.byType(PinPad)).onCancel();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('NIGHTLY REPORT'), findsNothing);
        await tester.tap(find.text('MOTION DETECTED'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        tester.widget<PinPad>(find.byType(PinPad)).onUnlock();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('NIGHTLY REPORT'), findsOneWidget);
      final yesterday = find.bySemanticsLabel(
        RegExp('Report for ${previous.day} '),
      );
      await tester.ensureVisible(yesterday);
      await tester.pump();
      await tester.tap(yesterday);
      await tester.pump();
      expect(find.textContaining('Peak change 13 dB'), findsOneWidget);
      expect(find.text('02:15:00'), findsOneWidget);
      await tester.ensureVisible(find.bySemanticsLabel('Night monitoring'));
      await tester.pump();
      expect(find.bySemanticsLabel('Night monitoring'), findsOneWidget);
      expect(find.text('00:00 – 06:00  ·  DAILY'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Night monitoring'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Monitoring off'), findsOneWidget);
      expect(find.text('SIGNAL'), findsNothing);
      if (size.width > size.height) {
        await tester.tap(find.bySemanticsLabel('Night monitoring'));
        final tab = tester.getCenter(find.text('MOTION DETECTED').last);
        final saver = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Screensaver',
        );
        await tester.pump(const Duration(seconds: 119));
        expect(saver, findsNothing);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 2));
        expect(saver, findsOneWidget);
        expect(find.text('MOTION DETECTED'), findsNothing);
        await tester.tapAt(tab);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(saver, findsNothing);
        expect(find.text('MOTION DETECTED'), findsOneWidget);
        expect(find.byType(PinPad), findsNothing);
      } else {
        await tester.tap(find.text('HOME').last);
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('NIGHTLY REPORT'), findsNothing);
    });
  }
}
