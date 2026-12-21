import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_clock/energy_circuit.dart';

void main() {
  testWidgets('four distinct finishes and only live circuits tick', (
    tester,
  ) async {
    const clips = ['night', 'sunny', 'rainy', 'storm'];
    expect(clips.map(circuitFinish).toSet(), hasLength(4));

    Future<void> show(
      String clip,
      int mask, {
      bool reduced = false,
      bool visible = true,
    }) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: TickerMode(
            enabled: visible,
            child: Center(
              child: SizedBox(
                width: 400,
                height: 550,
                child: EnergyCircuit(
                  finish: circuitFinish(clip),
                  lights: mask & 1 != 0,
                  cooling: mask & 2 != 0,
                  screens: mask & 4 != 0,
                  watts: 900,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.binding.transientCallbackCount,
        mask == 0 || reduced || !visible ? 0 : 1,
      );
      expect(tester.takeException(), isNull);
    }

    for (final clip in clips) {
      for (final mask in [0, 1, 2, 4, 7]) {
        await show(clip, mask);
      }
    }
    await show('night', 7, reduced: true);
    await show('night', 7, visible: false);
    await show('night', 7);
    await show('night', 0);
  });
}
