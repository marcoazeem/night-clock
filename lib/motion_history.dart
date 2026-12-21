import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class MotionDay {
  MotionDay(this.date);
  final DateTime date;
  final observed = List<bool>.filled(6, false);
  final hourly = List<int>.filled(6, 0);
  final recent = <DateTime>[];
  int peak = 0;
  int samples = 0;
  int limitedSamples = 0;
  int get count => hourly.fold(0, (total, n) => total + n);

  Map<String, Object> toJson() => {
    'day': date.toIso8601String(),
    'hours': hourly,
    'observed': observed,
    'peak': peak,
    'samples': samples,
    'limited': limitedSamples,
    'recent': recent.map((t) => t.toIso8601String()).toList(),
  };

  factory MotionDay.restore(Map<String, dynamic> data) {
    final day = MotionDay(DateTime.parse(data['day']));
    day.observed.setAll(0, (data["observed"] as List).cast<bool>().take(6));
    day.hourly.setAll(0, (data['hours'] as List).cast<int>().take(6));
    day.peak = data['peak'];
    day.samples = data['samples'];
    day.limitedSamples = data['limited'];
    day.recent.addAll(
      (data['recent'] as List).cast<String>().take(5).map(DateTime.parse),
    );
    return day;
  }
}

/// Local calendar days, including the current night and seven prior nights.
class MotionHistory {
  static const _key = 'motionHistory.v1';
  final days = <DateTime, MotionDay>{};
  SharedPreferences? _prefs;
  DateTime? _today;
  bool _dirty = false;
  bool saveFailed = false;

  Future<void> load(DateTime now) async {
    try {
      final prefs = _prefs = await SharedPreferences.getInstance();
      for (final raw in prefs.getStringList(_key) ?? const <String>[]) {
        try {
          final day = MotionDay.restore(jsonDecode(raw));
          days[day.date] = day;
        } catch (_) {
          // A damaged entry shouldn't discard other nights.
          _dirty = true;
        }
      }
    } catch (_) {
      saveFailed = true;
    }
    roll(now);
    await flush();
  }

  void roll(DateTime now) {
    if (_today?.day == now.day &&
        _today?.month == now.month &&
        _today?.year == now.year) {
      return;
    }
    final today = _today = DateTime(now.year, now.month, now.day);
    final first = DateTime(now.year, now.month, now.day - 7);
    final before = days.length;
    days.removeWhere((date, _) => date.isBefore(first) || date.isAfter(today));
    if (days.length != before) _dirty = true;
  }

  void record(
    DateTime time, {
    required int range,
    required bool event,
    required bool limited,
  }) {
    if (time.hour >= 6) return;
    roll(time);
    final day = days.putIfAbsent(_today!, () => MotionDay(_today!));
    day.observed[time.hour] = true;
    day.samples++;
    if (limited) day.limitedSamples++;
    day.peak = max(day.peak, range);
    _dirty = true;
    if (event) {
      day.hourly[time.hour]++;
      day.recent.insert(0, time);
      if (day.recent.length > 5) day.recent.removeLast();
    }
    // Save events immediately, batch uneventful readings to limit flash writes.
    if (event || day.samples == 1 || day.samples % 120 == 0) flush();
  }

  Future<void> flush() async {
    if (!_dirty || _prefs == null) return;
    _dirty = false;
    try {
      saveFailed = !await _prefs!.setStringList(
        _key,
        days.values.map(jsonEncode).toList(),
      );
    } catch (_) {
      saveFailed = true;
    }
    if (saveFailed) _dirty = true;
  }
}
