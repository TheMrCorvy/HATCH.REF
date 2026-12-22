import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/naming/kaiju_name_generator.dart';

void main() {
  group('generateKaijuName', () {
    test(
      'generates valid uppercase JoJo-inspired designations for godzilla',
      () {
        final pool = getPoolForKaijuType('godzilla');
        for (var i = 0; i < 30; i++) {
          final name = generateKaijuName('godzilla', random: Random(i));
          expect(pool.contains(name), isTrue);
          expect(name, matches(RegExp(r'^[A-Z]+(_[A-Z]+){1,4}$')));
        }
      },
    );

    test(
      'generates valid designations for cyber_godzilla including legendary tier',
      () {
        final pool = getPoolForKaijuType('cyber_godzilla');
        for (var i = 0; i < 30; i++) {
          final name = generateKaijuName('cyber_godzilla', random: Random(i));
          expect(pool.contains(name), isTrue);
        }
        expect(pool.contains('GOLD_EXPERIENCE_REQUIEM'), isTrue);
      },
    );

    test('falls back to godzilla pool for unknown kaiju types', () {
      final godzillaPool = getPoolForKaijuType('godzilla');
      final fallbackName = generateKaijuName(
        'unknown_titan',
        random: Random(42),
      );
      expect(godzillaPool.contains(fallbackName), isTrue);
    });
  });
}
