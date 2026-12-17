import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/age_phase.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KaijuStateNotifier', () {
    late OfflineStorageService storage;
    late KaijuStateNotifier notifier;

    setUp(() async {
      await PluginRegistry().loadBundledPocManifest();
      storage = OfflineStorageService();
      notifier = KaijuStateNotifier(storage: storage);
    });

    tearDown(() {
      notifier.dispose();
    });

    test('starts with 240 credits and allows buying 2 Kaijus at 120 CR each',
        () {
      expect(notifier.state.credits, 240);
      expect(notifier.state.ownedKaijus, isEmpty);

      final bought1 = notifier.buyKaiju(kaijuType: 'godzilla', price: 120);
      expect(bought1, isTrue);
      expect(notifier.state.credits, 120);
      expect(notifier.state.ownedKaijus.length, 1);
      expect(notifier.state.activeKaijuId, notifier.state.ownedKaijus.first.id);

      final bought2 =
          notifier.buyKaiju(kaijuType: 'cyber_godzilla', price: 120);
      expect(bought2, isTrue);
      expect(notifier.state.credits, 0);
      expect(notifier.state.ownedKaijus.length, 2);

      // 3rd purchase fails due to 0 credits
      final bought3 = notifier.buyKaiju(kaijuType: 'godzilla', price: 120);
      expect(bought3, isFalse);
      expect(notifier.state.ownedKaijus.length, 2);
    });

    test('switches active Kaiju and executes eat action clamping hunger at 100',
        () {
      notifier.buyKaiju(kaijuType: 'godzilla', price: 120);
      notifier.buyKaiju(kaijuType: 'cyber_godzilla', price: 120);

      final secondId = notifier.state.ownedKaijus[1].id;
      notifier.switchActiveKaiju(secondId);
      expect(notifier.state.activeKaijuId, secondId);

      final eatConfig = PluginRegistry()
          .getEnabledUserActions(kaijuPhase: AgePhase.child)
          .firstWhere((a) => a.id == 'eat');

      final res = notifier.executePluginAction(
        eatConfig,
        autoResetToIdle: false,
      );
      expect(res?.success, isTrue);

      final updated = notifier.state.activeKaiju!;
      expect(updated.hunger, 100); // 80 + 25 clamped to 100
      expect(updated.energy, 75); // 80 - 5
      expect(updated.happiness, 85); // 80 + 5
      expect(updated.currentActionState, 'eating');
    });
  });
}
