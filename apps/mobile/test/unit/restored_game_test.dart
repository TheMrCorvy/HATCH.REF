import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/game_state.dart';

void main() {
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
    });
    final specimen = game.ownedKaijus.single;
    expect(specimen.hunger, 80);
    expect(game.terminalLogs, ['ready']);
    expect(specimen.extendedStats, {'hp': 42});
    expect(specimen.statusFlags, {'sleeping': true});
    expect(() => game.ownedKaijus[0] = specimen, throwsUnsupportedError);
    expect(() => game.terminalLogs.clear(), throwsUnsupportedError);
    expect(() => specimen.extendedStats.clear(), throwsUnsupportedError);
    expect(() => specimen.statusFlags.clear(), throwsUnsupportedError);
    expect(GameState.fromJson(game.toJson()).toJson(), game.toJson());
  });
}
