import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'motion_history.dart';

class MotionSignal {
  final readings = <int>[];
  int? threshold;
  int range = 0;
  bool active = false;

  bool feed(int value) {
    readings.add(value);
    if (threshold == null) {
      if (readings.length == 30) {
        final changes = [
          for (var i = 1; i < 30; i++) (readings[i] - readings[i - 1]).abs(),
        ]..sort();
        threshold = max(4, 2 * changes[26] + 1);
        readings.clear();
      }
      return false;
    }
    if (readings.length > 60) readings.removeAt(0);
    final window = readings.skip(max(0, readings.length - 6));
    range = window.reduce(max) - window.reduce(min);
    final was = active;
    active = range >= threshold!;
    return active && !was;
  }
}

class MotionMonitor extends ChangeNotifier {
  MotionMonitor({this.now = DateTime.now});
  final DateTime Function() now;
  static const channel = MethodChannel('night_clock/motion');
  bool supported = false, enabled = true;
  bool _visible = false, _busy = false;
  Timer? _timer;
  int _generation = 0;
  MotionSignal signal = MotionSignal();
  final history = MotionHistory();
  int? current;
  DateTime? changed;
  bool get running => _timer != null;
  bool get limited =>
      changed != null &&
      now().difference(changed!) >= const Duration(seconds: 30);

  Future<void> initialize() async {
    try {
      if (await channel.invokeMethod<bool>('supported') != true) return;
      await history.load(now());
      supported = true;
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
    if (_visible && supported) {
      sync();
      notifyListeners();
    }
  }

  void visible(bool value) {
    _visible = value;
    sync();
  }

  void sync() {
    final time = now();
    if (supported) history.roll(time);
    final run = _visible && supported && enabled && time.hour < 6;
    if (run == running) return;
    _timer?.cancel();
    _timer = null;
    history.flush();
    if (run) {
      _timer = Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => _sample(),
      );
    }
    recalibrate();
  }

  void recalibrate() {
    _generation++;
    signal = MotionSignal();
    current = null;
    changed = null;
    notifyListeners();
  }

  void toggle(bool value) {
    enabled = value;
    sync();
    notifyListeners();
  }

  Future<void> _sample() async {
    sync();
    if (!running || _busy) return;
    final generation = _generation;
    _busy = true;
    int? value;
    try {
      value = await channel
          .invokeMethod<int>('rssi')
          .timeout(const Duration(seconds: 2));
    } on PlatformException {
      value = null;
    } on MissingPluginException {
      value = null;
    } on TimeoutException {
      value = null;
    } finally {
      _busy = false;
    }
    if (generation != _generation) return;
    sync();
    if (!running) return;
    if (value == null || value <= -127 || value >= 0) {
      recalibrate();
      return;
    }
    final time = now();
    if (value != current) {
      changed = time;
    }
    current = value;
    final calibrated = signal.threshold != null;
    final event = signal.feed(value);
    if (calibrated) {
      history.record(time, range: signal.range, event: event, limited: limited);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _visible = false;
    _generation++;
    _timer?.cancel();
    history.flush();
    super.dispose();
  }
}
