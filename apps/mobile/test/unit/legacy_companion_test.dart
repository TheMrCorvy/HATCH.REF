import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/game_state.dart';
import 'package:tamagotchi_mobile/core/naming/kaiju_name_generator.dart';

void main() {
  test(
    'old saves migrate once without re-rolling names or replacing companions',
    () {
      final now = DateTime.utc(2026);
      final save = {
        'credits': 34,
        'activeKaijuId': 'b',
        'ownedKaijus': [
          {
            'id': 'a',
            'kaijuType': 'godzilla',
            'nickname': 'CRAZY_DIAMOND_PULSE',
          },
          {
            'id': 'b',
            'kaijuType': 'cyber_godzilla',
            'nickname': 'GOLD_EXPERIENCE_REQUIEM',
            'energy': 37,
            'currentActionState': 'sleeping',
            'sleepCheckpoint': now.toIso8601String(),
          },
          {'id': 'c', 'kaijuType': 'godzilla', 'nickname': 'My CRAZY_DIAMOND'},
          {'id': 'd', 'kaijuType': 'other', 'nickname': 'Kai'},
        ],
      };
      final game = GameState.fromJson(save, now: now);
      expect(game.credits, 34);
      expect(game.ownedKaijus.map((k) => k.kaijuType.value), [
        'pipscale',
        'boltbud',
        'pipscale',
        'other',
      ]);
      expect(game.ownedKaijus.map((k) => k.nickname), [
        'MENDING_OPAL_PULSE',
        'GILDED_SEED_ENCORE',
        'My CRAZY_DIAMOND',
        'Kai',
      ]);
      final selected = game.activeKaiju!;
      expect(selected.id.value, 'b');
      expect(selected.energy, 37);
      expect(selected.sleepCheckpoint, now);
      expect(
        GameState.fromJson(game.toJson(), now: now).toJson(),
        game.toJson(),
      );
    },
  );
  test(
    'all 41 active designations are distinct, formatted and fit the limit',
    () {
      final names = [
        ...getPoolForKaijuType('pipscale'),
        ...getPoolForKaijuType('boltbud'),
      ];
      expect(names, hasLength(41));
      expect(names.toSet(), hasLength(41));
      for (final name in names) {
        expect(name, matches(RegExp(r'^[A-Z]+(_[A-Z]+){1,4}$')));
        expect(name.length, lessThanOrEqualTo(24));
      }
    },
  );
}
