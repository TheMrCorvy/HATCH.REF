import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/naming/kaiju_name_generator.dart';

void main() {
  group('generateKaijuName', () {
    test('generates valid uppercase themed designations for pipscale', () {
      final pool = getPoolForKaijuType('pipscale');
      for (var i = 0; i < 30; i++) {
        final name = generateKaijuName('pipscale', random: Random(i));
        expect(pool.contains(name), isTrue);
        expect(name, matches(RegExp(r'^[A-Z]+(_[A-Z]+){1,4}$')));
      }
    });

    test(
      'generates valid designations for boltbud including legendary tier',
      () {
        final pool = getPoolForKaijuType('boltbud');
        for (var i = 0; i < 30; i++) {
          final name = generateKaijuName('boltbud', random: Random(i));
          expect(pool.contains(name), isTrue);
        }
        expect(pool.contains('GILDED_SEED_ENCORE'), isTrue);
      },
    );

    test('falls back to pipscale pool for unknown kaiju types', () {
      final pipscalePool = getPoolForKaijuType('pipscale');
      final fallbackName = generateKaijuName(
        'unknown_titan',
        random: Random(42),
      );
      expect(pipscalePool.contains(fallbackName), isTrue);
    });
  });
}
