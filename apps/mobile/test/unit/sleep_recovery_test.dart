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
  setUpAll(() => registry.loadBundledPocManifest());
  Future<void> wakeAndTravel(WidgetTester tester) async {
    for (final ms in [1800, 2200, 800, 800]) {
      await tester.pump(Duration(milliseconds: ms));
    }
  }

  testWidgets('sleep starts at one, recovers after entry and wakes into Play', (
    tester,
  ) async {
    final now = tester.binding.clock.now;
    final storage = OfflineStorageService();
    final kaiju = KaijuInstance(
      id: const KaijuId('1'),
      kaijuType: const KaijuTypeKey('godzilla'),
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
    'standby and offline recovery preserve partial ticks and cap at 100',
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
      expect(restored.isSleeping, isTrue);
      expect(restored.energy, 100);
      expect(restored.hunger, 60);
      expect(restored.happiness, 68);
      final finish = game.executePluginAction(eat);
      await wakeAndTravel(tester);
      expect(await finish, isA<Applied>());
      expect(game.state.activeKaiju!.energy, 95);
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
