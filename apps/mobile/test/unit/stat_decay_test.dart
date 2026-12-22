import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/state/stat_decay_calculator.dart';

void main() {
  group('computeElapsedOfflineState', () {
    final t0 = DateTime(2026, 10, 31, 10, 0, 0);

    test('ignores elapsed intervals under 0.02 hours (< 1.2 minutes)', () {
      final kaiju = KaijuInstance(
        id: const KaijuId('k1'),
        kaijuType: const KaijuTypeKey('godzilla'),
        nickname: 'CRAZY_DIAMOND',
        hunger: 80,
        energy: 80,
        happiness: 80,
        lastInteractionTimestamp: t0,
      );

      final result = computeElapsedOfflineState(
        kaiju: kaiju,
        currentTime: t0.add(const Duration(seconds: 30)),
        isActive: true,
      );

      expect(result.hunger, 80);
      expect(result.energy, 80);
      expect(result.happiness, 80);
      expect(result.lastInteractionTimestamp, t0);
    });

    test(
      'applies 1.0x decay rate to active Kaiju (-5 H, -4 E, -6 M per hour)',
      () {
        final kaiju = KaijuInstance(
          id: const KaijuId('k1'),
          kaijuType: const KaijuTypeKey('godzilla'),
          nickname: 'CRAZY_DIAMOND',
          hunger: 80,
          energy: 80,
          happiness: 80,
          lastInteractionTimestamp: t0,
        );

        // 2 hours elapsed: H -10, E -8, M -12
        final t2h = t0.add(const Duration(hours: 2));
        final result = computeElapsedOfflineState(
          kaiju: kaiju,
          currentTime: t2h,
          isActive: true,
        );

        expect(result.hunger, 70);
        expect(result.energy, 72);
        expect(result.happiness, 68);
        expect(result.lastInteractionTimestamp, t2h);
      },
    );

    test('applies 0.1x decay rate to standby Kaiju', () {
      final kaiju = KaijuInstance(
        id: const KaijuId('k2'),
        kaijuType: const KaijuTypeKey('cyber_godzilla'),
        nickname: 'STAR_PLATINUM',
        hunger: 80,
        energy: 80,
        happiness: 80,
        lastInteractionTimestamp: t0,
      );

      // 10 hours elapsed in standby (0.1x): H -5, E -4, M -6
      final t10h = t0.add(const Duration(hours: 10));
      final result = computeElapsedOfflineState(
        kaiju: kaiju,
        currentTime: t10h,
        isActive: false,
      );

      expect(result.hunger, 75);
      expect(result.energy, 76);
      expect(result.happiness, 74);
    });

    test('clamps all core stats at 0 without throwing failure in PoC', () {
      final kaiju = KaijuInstance(
        id: const KaijuId('k1'),
        kaijuType: const KaijuTypeKey('godzilla'),
        nickname: 'CRAZY_DIAMOND',
        hunger: 20,
        energy: 20,
        happiness: 20,
        lastInteractionTimestamp: t0,
      );

      final result = computeElapsedOfflineState(
        kaiju: kaiju,
        currentTime: t0.add(const Duration(hours: 48)),
        isActive: true,
      );

      expect(result.hunger, 0);
      expect(result.energy, 0);
      expect(result.happiness, 0);
    });
  });
}
