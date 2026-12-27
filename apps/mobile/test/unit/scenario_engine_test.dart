import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/care_outcome.dart';
import 'package:tamagotchi_mobile/models/purchase.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import '../fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PluginSnapshot snapshot;
  setUp(() async {
    snapshot = await PluginRegistry().loadBundledManifest();
  });
  testWidgets('independent trips replay identically after switching back', (
    tester,
  ) async {
    Future<Map<String, Object?>> replay() async {
      final storage = OfflineStorageService();
      final start = tester.binding.clock.now();
      DateTime now() =>
          DateTime.utc(2026).add(tester.binding.clock.now().difference(start));
      final game = KaijuStateNotifier(
        storage: storage,
        registry: snapshot,
        adoption: fixedAdoption(),
        now: now,
      );
      addTearDown(game.dispose);
      final a = (game.buyKaiju(firstItem) as Purchased).id;
      final b = (game.buyKaiju(secondItem) as Purchased).id;
      Future<void> advance(int ms) => tester.pump(Duration(milliseconds: ms));
      void poses(String first, String second) {
        expect(game.state.ownedKaijus.map((k) => k.currentActionState), [
          first,
          second,
        ]);
      }

      final meal = game.executePluginAction(eat);
      await advance(400);
      game.switchActiveKaiju(b);
      final fun = game.executePluginAction(play);
      await advance(1800);
      poses('fade_to_black', 'walking_out');
      game.switchActiveKaiju(a);
      expect(game.travelFor(a), (
        entryAtWake: null,
        duration: const Duration(milliseconds: 800),
        elapsed: Duration.zero,
      ));
      expect(game.travelFor(b), (
        entryAtWake: null,
        duration: const Duration(milliseconds: 2200),
        elapsed: const Duration(milliseconds: 1800),
      ));
      final before = game.state;
      final blocked = await game.executePluginAction(sleep) as Rejected;
      expect(blocked.cause, CareBlock.traveling);
      expect(game.state, same(before));
      await advance(800);
      poses('fade_from_black', 'fade_to_black');
      await advance(800);
      poses('eating', 'fade_from_black');
      expect((await meal as Applied).target, a);
      await advance(400);
      poses('eating', 'playing');
      expect((await fun as Applied).target, b);
      await advance(3000);
      poses('eating', 'idle');
      await advance(100);
      poses('idle', 'idle');
      expect(game.state.activeKaijuId, a);
      expect(
        game.state.ownedKaijus.map((k) => (k.hunger, k.energy, k.happiness)),
        [(100, 75, 85), (65, 60, 100)],
      );
      await storage.flush();
      final saved = storage.readGame(now: now())!.toJson();
      expect(saved, game.state.toJson());
      return saved;
    }

    expect(await replay(), await replay());
  });

  testWidgets('the wake origin stays fixed while another kaiju is deployed', (
    tester,
  ) async {
    final game = KaijuStateNotifier(
      storage: OfflineStorageService(),
      registry: snapshot,
      adoption: fixedAdoption(),
      now: tester.binding.clock.now,
    );
    final a = (game.buyKaiju(firstItem) as Purchased).id;
    final b = (game.buyKaiju(secondItem) as Purchased).id;
    await game.executePluginAction(sleep);
    await tester.pump(const Duration(milliseconds: 1200));
    final meal = game.executePluginAction(eat);
    game.switchActiveKaiju(b);
    await tester.pump(const Duration(milliseconds: 400));
    game.switchActiveKaiju(a);
    expect(game.travelFor(a)?.entryAtWake, const Duration(seconds: 2));
    expect(game.travelFor(a)?.elapsed, const Duration(milliseconds: 400));
    game.dispose();
    expect(await meal, isA<Rejected>());
  });
  testWidgets(
    'disposing the game cancels an in-flight trip without applying it',
    (tester) async {
      final storage = OfflineStorageService();
      final now = tester.binding.clock.now;
      final game = KaijuStateNotifier(
        storage: storage,
        registry: snapshot,
        adoption: fixedAdoption(),
        now: now,
      );
      game.buyKaiju(firstItem);
      final pending = game.executePluginAction(eat);
      await tester.pump(const Duration(milliseconds: 600));
      game.dispose();
      await tester.pump(const Duration(seconds: 10));
      expect((await pending as Rejected).cause, CareBlock.unavailable);
      await storage.flush();
      expect(storage.readGame(now: now())!.activeKaiju!.hunger, 80);
    },
  );
}
