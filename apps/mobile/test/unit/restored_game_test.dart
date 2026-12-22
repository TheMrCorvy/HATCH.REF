import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/game_state.dart';

import 'package:tamagotchi_mobile/state/game_transitions.dart';

void main() {
  test('repairs legacy selection, room and invalid time using one instant', () {
    final now = DateTime.utc(2026);
    for (final selection in [null, 'missing']) {
      final loaded = GameState.fromJson({
        'activeKaijuId': selection,
        'ownedKaijus': const [
          {
            'id': 'A',
            'kaijuType': 'titan',
            'nickname': 'Kai',
            'lastInteractionTimestamp': 'broken',
            'activeScenarioId': 'default_room',
            'currentActionState': 'walking_out',
          },
        ],
      }, now: now);
      expect(loaded.activeKaiju!.lastInteractionTimestamp, now);
      final game = restoreGame(loaded, null, now);
      expect(game.activeKaijuId?.value, 'A');
      expect(game.activeKaiju!.activeScenarioId.value, 'main_room');
      expect(game.activeKaiju!.currentActionState, 'idle');
      final logs = <String>['original'];
      final roster = [...game.ownedKaijus];
      final copied = game.copyWith(ownedKaijus: roster, terminalLogs: logs);
      logs.clear();
      roster.clear();
      expect(copied.terminalLogs, ['original']);
      expect(copied.activeKaiju!.id, game.activeKaijuId);
    }
  });

  test('restored collections reject edits and ignore malformed entries', () {
    final game = GameState.fromJson(const {
      'terminalLogs': ['ready', false],
      'ownedKaijus': [
        {'id': 'incomplete'},
        {
          'id': 'one',
          'kaijuType': 'titan',
          'nickname': 'Max',
          'hunger': 'invalid',
          'extendedStats': {'hp': 42, 'invalid': false},
          'statusFlags': {'sleeping': true, 'invalid': 0},
        },
      ],
    }, now: DateTime.utc(2026));
    final specimen = game.ownedKaijus.single;
    expect(specimen.hunger, 80);
    expect(game.terminalLogs, ['ready']);
    expect(specimen.extendedStats, {'hp': 42});
    expect(specimen.statusFlags, {'sleeping': true});
    expect(() => game.ownedKaijus[0] = specimen, throwsUnsupportedError);
    expect(() => game.terminalLogs.clear(), throwsUnsupportedError);
    expect(() => specimen.extendedStats.clear(), throwsUnsupportedError);
    expect(() => specimen.statusFlags.clear(), throwsUnsupportedError);
    expect(
      GameState.fromJson(game.toJson(), now: DateTime.utc(2026)).toJson(),
      game.toJson(),
    );
  });
}
