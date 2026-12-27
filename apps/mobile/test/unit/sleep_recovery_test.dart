import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/care_outcome.dart';
import '../fixtures.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final registry = PluginRegistry();
  setUpAll(() => registry.loadBundledManifest());
  Future<void> wakeAndTravel(WidgetTester tester) async {
    for (final ms in [1800, 2200, 800, 800]) {
      await tester.pump(Duration(milliseconds: ms));
    }
  }

  testWidgets('the last sleep tick wakes in place and stops charging', (
    tester,
  ) async {
    final storage = OfflineStorageService();
    final now = tester.binding.clock.now;
    final k = KaijuInstance(
      id: const KaijuId('full'),
      kaijuType: const KaijuTypeKey('pipscale'),
      nickname: 'Kai',
      lastInteractionTimestamp: now(),
      energy: 99,
    );
    await storage.writeGame(GameState(ownedKaijus: [k]));
    final game = KaijuStateNotifier(
      storage: storage,
      registry: registry.current,
      adoption: fixedAdoption(),
      now: now,
    );
    addTearDown(game.dispose);
    KaijuInstance active() => game.state.activeKaiju!;
    expect(await game.executePluginAction(sleep), isA<Applied>());
    await tester.pump(const Duration(milliseconds: 8199));
    expect(active().isSleeping, isTrue);
    expect(active().energy, 99);
    await tester.pump(const Duration(milliseconds: 1));
    expect(active().currentActionState, 'idle');
    expect(active().activeScenarioId, k.activeScenarioId);
    expect(active().energy, 100);
    expect(active().sleepCheckpoint, isNull);
    expect(game.travelFor(k.id), isNull);
    expect(active().hunger, 70);
    final rested = active();
    expect(await game.executePluginAction(sleep), isA<Rejected>());
    await tester.pump(const Duration(seconds: 30));
    expect(active(), same(rested));
    expect(
      storage.readGame(now: now())!.activeKaiju!.toJson(),
      rested.toJson(),
    );
  });

  testWidgets('sleep starts at one, recovers after entry and wakes into Play', (
    tester,
  ) async {
    final now = tester.binding.clock.now;
    final storage = OfflineStorageService();
    final kaiju = KaijuInstance(
      id: const KaijuId('1'),
      kaijuType: const KaijuTypeKey('pipscale'),
      nickname: 'C',
      lastInteractionTimestamp: now(),
      energy: 0,
      happiness: 0,
    );
    await storage.writeGame(GameState(ownedKaijus: [kaiju]));
    final game = KaijuStateNotifier(
      storage: storage,
      registry: registry.current,
      adoption: fixedAdoption(),
      now: now,
    );
    KaijuInstance active() => game.state.activeKaiju!;

    expect(await game.executePluginAction(eat), isA<Rejected>());
    expect(await game.executePluginAction(sleep), isA<Applied>());
    expect(active().energy, 1);
    expect(active().hunger, 70);
    expect(game.state.terminalLogs.last, contains('Energy +1%'));
    await tester.pump(const Duration(milliseconds: 8199));
    expect(await game.executePluginAction(sleep), isA<Rejected>());
    expect(active().energy, 1);
    expect(active().hunger, 70);
    await tester.pump(const Duration(milliseconds: 1));
    expect(active().energy, 6);
    expect(await game.executePluginAction(play), isA<Rejected>());
    expect(active().isSleeping, isTrue);
    await tester.pump(const Duration(seconds: 10));
    expect(active().energy, 16);
    final finish = game.executePluginAction(play);
    await wakeAndTravel(tester);
    expect(await finish, isA<Applied>());
    expect(active().energy, 0);
    expect(active().currentActionState, 'playing');
    expect(active().sleepCheckpoint, isNull);
    await tester.pump(const Duration(seconds: 8));
    expect(active().energy, 0);
    expect(active().currentActionState, 'idle');
    expect(await game.executePluginAction(eat), isA<Rejected>());
    game.dispose();
  });

  testWidgets(
    'standby preserves partial ticks and offline decay starts after waking',
    (tester) async {
      final storage = OfflineStorageService();
      KaijuStateNotifier load() => KaijuStateNotifier(
        storage: storage,
        registry: registry.current,
        adoption: fixedAdoption(),
        now: tester.binding.clock.now,
      );
      var game = load();
      game.buyKaiju(firstItem);
      game.buyKaiju(secondItem);
      final id = game.state.activeKaiju!.id;
      await game.executePluginAction(sleep);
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
      expect(restored.isSleeping, isFalse);
      expect(restored.sleepCheckpoint, isNull);
      expect(restored.activeScenarioId.value, 'main_room');
      expect(restored.energy, 92);
      expect(restored.hunger, 60);
      expect(restored.happiness, 68);
      final finish = game.executePluginAction(eat);
      for (final ms in [2200, 800, 800]) {
        await tester.pump(Duration(milliseconds: ms));
      }
      expect(await finish, isA<Applied>());
      expect(game.state.activeKaiju!.energy, 87);
      expect(
        storage
            .readGame(now: tester.binding.clock.now())!
            .activeKaiju!
            .sleepCheckpoint,
        isNull,
      );
      game.dispose();
    },
  );
}
