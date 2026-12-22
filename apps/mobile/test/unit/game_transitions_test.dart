import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/models/purchase.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/game_transitions.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import '../fixtures.dart';

void main() {
  final now = DateTime.utc(2026);
  final first = KaijuInstance(
    id: const KaijuId('first'),
    kaijuType: const KaijuTypeKey('godzilla'),
    nickname: 'A',
    lastInteractionTimestamp: now.subtract(const Duration(hours: 1)),
  );
  test('missing selection uses the first specimen for active decay', () {
    final saved = GameState(
      activeKaijuId: const KaijuId('missing'),
      ownedKaijus: [first],
    );
    final restored = restoreGame(saved, null, now);
    expect(restored.activeKaijuId, first.id);
    expect(restored.activeKaiju!.hunger, 75);
  });
  test('negative prices fail before constructing a catalog offer', () {
    expect(() => CreditPrice(-1), throwsArgumentError);
  });
  testWidgets('independent action resets preserve the selection and log', (
    tester,
  ) async {
    final storage = OfflineStorageService();
    final a = first.copyWith(
      activeScenarioId: const ScenarioKey('city'),
      lastInteractionTimestamp: now,
    );
    final b = a.copyWith(id: const KaijuId('B'));
    await storage.writeGame(GameState(ownedKaijus: [a, b]));
    final game = KaijuStateNotifier(
      storage: storage,
      adoption: fixedAdoption(),
      registry: await PluginRegistry().loadBundledPocManifest(),
      now: () => now,
    );
    addTearDown(game.dispose);
    await game.executePluginAction(eat);
    await tester.pump(const Duration(milliseconds: 50));
    game.switchActiveKaiju(b.id);
    await game.executePluginAction(eat);
    final logs = game.state.terminalLogs;
    await tester.pump(const Duration(milliseconds: 3450));
    expect(game.state.ownedKaijus.first.currentActionState, 'idle');
    expect(game.state.activeKaiju!.currentActionState, 'eating');
    await tester.pump(const Duration(milliseconds: 50));
    await storage.flush();
    expect(game.state.terminalLogs, same(logs));
    expect(
      storage.readGame(now: now)!.ownedKaijus.map((e) => e.currentActionState),
      ['idle', 'idle'],
    );
  });
}
