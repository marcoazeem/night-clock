import 'package:flutter_test/flutter_test.dart';
import 'package:night_clock/motion_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'restore eight local dates across New Year and distinguish missing readings',
    () async {
      SharedPreferences.setMockInitialValues({});
      final history = MotionHistory();
      await history.load(DateTime(2026, 12, 24));
      for (var i = 24; i <= 32; i++) {
        history.record(
          DateTime(2026, 12, i, 1),
          range: 1,
          event: false,
          limited: true,
        );
      }
      for (var i = 0; i < 8; i++) {
        history.record(
          DateTime(2027, 1, 1, 3, i),
          range: i + 2,
          event: true,
          limited: false,
        );
      }
      history.record(
        DateTime(2027, 1, 1, 6),
        range: 99,
        event: true,
        limited: false,
      );
      await history.flush();
      final restored = MotionHistory();
      await restored.load(DateTime(2027, 1, 1, 12));
      expect(restored.days.length, 8);
      expect(restored.days.containsKey(DateTime(2026, 12, 24)), isFalse);
      expect(restored.days[DateTime(2026, 12, 25)]!.count, 0);
      final day = restored.days[DateTime(2027, 1, 1)]!;
      expect(day.observed, [false, true, false, true, false, false]);
      expect(day.hourly, [0, 0, 0, 8, 0, 0]);
      expect(day.peak, 9);
      expect(day.samples, 9);
      expect(day.limitedSamples, 1);
      expect(day.recent.map((t) => t.minute), [7, 6, 5, 4, 3]);
    },
  );
}
