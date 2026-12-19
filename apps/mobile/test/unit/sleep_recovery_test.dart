import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/age_phase.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final registry = PluginRegistry();
  setUpAll(() => registry.loadBundledPocManifest());
  actions() => registry.getEnabledUserActions(kaijuPhase: AgePhase.child);

  testWidgets('sleep starts at one, recovers after entry and wakes into Play', (
    tester,
  ) async {
    final now = tester.binding.clock.now;
    final storage = OfflineStorageService();
    final kaiju = KaijuInstance(
      id: '1',
      kaijuType: 'godzilla',
      nickname: 'C',
      lastInteractionTimestamp: now(),
      energy: 0,
      happiness: 0,
    );
    await storage.writeGame(GameState(ownedKaijus: [kaiju]));
    final game = KaijuStateNotifier(storage: storage, now: now);
    final [eat, sleep, play] = actions();
    KaijuInstance active() => game.state.activeKaiju!;

    expect(game.executePluginAction(eat)!.success, isFalse);
    expect(game.executePluginAction(sleep)!.success, isTrue);
    expect(active().energy, 1);
    expect(active().hunger, 70);
    expect(game.state.terminalLogs.last, contains('Energy +1%'));
    await tester.pump(const Duration(milliseconds: 8199));
    expect(game.executePluginAction(sleep)!.success, isFalse);
    expect(active().energy, 1);
    expect(active().hunger, 70);
    await tester.pump(const Duration(milliseconds: 1));
    expect(active().energy, 6);
    expect(game.executePluginAction(play)!.success, isFalse);
    expect(active().isSleeping, isTrue);
    await tester.pump(const Duration(seconds: 10));
    expect(active().energy, 16);
    expect(game.executePluginAction(play)!.success, isTrue);
    expect(active().energy, 0);
    expect(active().currentActionState, 'playing');
    expect(active().sleepCheckpoint, isNull);
    await tester.pump(const Duration(seconds: 8));
    expect(active().energy, 0);
    expect(active().currentActionState, 'idle');
    expect(game.executePluginAction(eat)!.success, isFalse);
    game.dispose();
  });

  testWidgets(
    'standby and offline recovery preserve partial ticks and cap at 100',
    (tester) async {
      final storage = OfflineStorageService();
      KaijuStateNotifier load() =>
          KaijuStateNotifier(storage: storage, now: tester.binding.clock.now);
      final [eat, sleep, _] = actions();
      var game = load();
      game.buyKaiju(kaijuType: 'godzilla', price: 120);
      game.buyKaiju(kaijuType: 'cyber_godzilla', price: 120);
      final id = game.state.activeKaiju!.id;
      game.executePluginAction(sleep);
      expect(game.state.activeKaiju!.energy, 80);
      game.switchActiveKaiju(game.state.ownedKaijus.last.id);
      await tester.pump(const Duration(seconds: 9));
      expect(game.state.ownedKaijus.first.energy, 85);
      expect(game.state.activeKaiju!.energy, 80);
      game.dispose();
      await tester.pump(const Duration(seconds: 8));
      game = load();
      game.switchActiveKaiju(id);
      expect(game.state.activeKaiju!.energy, 90);
      await tester.pump(const Duration(milliseconds: 1200));
      expect(game.state.activeKaiju!.energy, 95);
      game.dispose();
      await tester.pump(const Duration(hours: 2));
      game = load();
      final restored = game.state.activeKaiju!;
      expect(restored.isSleeping, isTrue);
      expect(restored.energy, 100);
      expect(restored.hunger, 60);
      expect(restored.happiness, 68);
      expect(game.executePluginAction(eat)!.success, isTrue);
      expect(game.state.activeKaiju!.energy, 95);
      expect(storage.readGame()!.activeKaiju!.sleepCheckpoint, isNull);
      game.dispose();
    },
  );
}
