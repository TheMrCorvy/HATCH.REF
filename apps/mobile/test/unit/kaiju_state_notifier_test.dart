import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/care_outcome.dart';
import 'package:tamagotchi_mobile/models/purchase.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import '../fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OfflineStorageService storage;
  late KaijuStateNotifier game;
  final now = DateTime.utc(2026);
  setUp(() async {
    storage = OfflineStorageService();
    game = KaijuStateNotifier(
      storage: storage,
      registry: await PluginRegistry().loadBundledManifest(),
      adoption: fixedAdoption(),
      now: () => now,
    );
  });
  tearDown(() => game.dispose());

  test(
    'typed commands preserve ownership and selection on rejection',
    () async {
      final Future<CareOutcome> Function(ActionKey) care =
          game.executePluginAction;
      final PurchaseOutcome Function(CatalogItemId) buy = game.buyKaiju;
      final SwitchResult Function(KaijuId) select = game.switchActiveKaiju;
      expect(await care(eat), isA<NoCompanion>());
      expect(buy(const CatalogItemId('missing')), isA<UnknownItem>());
      expect(game.state.credits, 240);
      expect(game.state.ownedKaijus, isEmpty);
      final first = buy(firstItem) as Purchased;
      expect(first.paid.value, 120);
      expect(game.state.credits, 120);
      expect(game.state.activeKaijuId, first.id);
      final second = buy(secondItem) as Purchased;
      expect(game.state.activeKaijuId, first.id);
      expect(game.state.credits, 0);
      final denied = buy(firstItem) as InsufficientFunds;
      expect(denied.availableCredits, 0);
      expect(denied.requiredPrice.value, 120);
      expect(game.state.ownedKaijus, hasLength(2));
      final prior = game.state;
      final saved = storage.readGame(now: now)!.toJson();
      expect(select(const KaijuId('missing')), SwitchResult.notOwned);
      expect(game.state, same(prior));
      expect(storage.readGame(now: now)!.toJson(), saved);
      expect(select(second.id), SwitchResult.selected);
      expect(game.state.activeKaijuId, second.id);
      expect(
        (await care(const ActionKey('invented')) as Rejected).cause,
        CareBlock.unavailable,
      );
    },
  );

  testWidgets(
    'Eat targets the deployed companion and reports actual capped changes',
    (tester) async {
      game.buyKaiju(firstItem);
      final second = game.buyKaiju(secondItem) as Purchased;
      game.switchActiveKaiju(second.id);
      final result = game.executePluginAction(eat);
      for (final ms in [2200, 800, 800]) {
        await tester.pump(Duration(milliseconds: ms));
      }
      expect((await result as Applied).actual, (
        hunger: 20,
        energy: -5,
        happiness: 5,
      ));
      final updated = game.state.activeKaiju!;
      expect(
        (updated.hunger, updated.energy, updated.happiness),
        (100, 75, 85),
      );
      expect(updated.currentActionState, 'eating');
      await tester.pump(const Duration(seconds: 1));
      final repeat = await game.executePluginAction(eat) as Rejected;
      expect(repeat.cause, CareBlock.fullMeter);
      expect(game.state.activeKaiju, same(updated));
      await tester.pump(const Duration(milliseconds: 2500));
      expect(game.state.activeKaiju!.currentActionState, 'idle');
    },
  );
}
