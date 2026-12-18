import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/models/action_plugin_config.dart';
import 'package:tamagotchi_mobile/state/game_transitions.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';

void main() {
  test('missing selection uses the first specimen for active decay', () {
    final now = DateTime.utc(2026);
    final saved = GameState(activeKaijuId: 'missing', ownedKaijus: [
      KaijuInstance(
          id: 'first',
          kaijuType: 'godzilla',
          nickname: 'A',
          lastInteractionTimestamp: now.subtract(const Duration(hours: 1))),
    ]);
    final restored = restoreGame(saved, null, now);
    expect(restored.activeKaijuId, 'first');
    expect(restored.activeKaiju!.hunger, 75);
  });

  test('a negative price cannot grant credits or a specimen', () {
    final game = KaijuStateNotifier();
    addTearDown(game.dispose);
    expect(game.buyKaiju(kaijuType: 'godzilla', price: -1), isFalse);
    expect(game.state.credits, 240);
    expect(game.state.ownedKaijus, isEmpty);
  });

  testWidgets('overlapping actions return each specimen to idle independently',
      (tester) async {
    final storage = OfflineStorageService();
    final game = KaijuStateNotifier(storage: storage);
    addTearDown(game.dispose);
    game.buyKaiju(kaijuType: 'godzilla', price: 120);
    game.buyKaiju(kaijuType: 'cyber_godzilla', price: 120);
    const eat = ActionPluginConfig(
        id: 'eat',
        displayName: 'Eat',
        actionType: ActionType.userTriggered,
        targetScenarioId: 'default_room',
        parameters: {'duration_ms': 100, 'animation_sequence': 'eating'});
    game.executePluginAction(eat);
    await tester.pump(const Duration(milliseconds: 50));
    game.switchActiveKaiju(game.state.ownedKaijus.last.id);
    game.executePluginAction(eat);
    await tester.pump(const Duration(milliseconds: 50));
    expect(game.state.ownedKaijus.first.currentActionState, 'idle');
    expect(game.state.activeKaiju!.currentActionState, 'eating');
    await tester.pump(const Duration(milliseconds: 50));
    expect(
        storage
            .readGame()!
            .ownedKaijus
            .map((entry) => entry.currentActionState),
        ['idle', 'idle']);
  });
}
