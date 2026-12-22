import 'package:tamagotchi_mobile/models/care_outcome.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tamagotchi_mobile/features/room/logic/room_actions.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';
import 'package:tamagotchi_mobile/state/wall_clock.dart';

void main() {
  testWidgets(
    'a meal finishes on the traveler after Room closes and selection changes',
    (tester) async {
      final snapshot = await PluginRegistry().loadBundledPocManifest();
      final storage = OfflineStorageService();
      final now = tester.binding.clock.now;
      final first = KaijuInstance(
        id: const KaijuId('A'),
        kaijuType: const KaijuTypeKey('godzilla'),
        nickname: 'Alpha',
        lastInteractionTimestamp: now(),
      );
      final second = first.copyWith(id: const KaijuId('B'), nickname: 'Beta');
      await storage.writeGame(
        GameState(activeKaijuId: first.id, ownedKaijus: [first, second]),
      );
      final scope = ProviderContainer(
        overrides: [
          pluginRegistryProvider.overrideWithValue(snapshot),
          offlineStorageProvider.overrideWithValue(storage),
          wallClockProvider.overrideWithValue(now),
        ],
      );
      addTearDown(scope.dispose);

      final game = scope.read(gameStateProvider.notifier);
      final buttons = scope.listen(roomActionsProvider, (p, n) {});
      final result =
          buttons.read().singleWhere((a) => a.label == 'EAT').execute!();
      KaijuInstance traveler() => game.state.ownedKaijus.first;
      Future<void> advance(int ms) => tester.pump(Duration(milliseconds: ms));
      expect(traveler().currentActionState, 'walking_out');
      buttons.close();
      await advance(400);
      game.switchActiveKaiju(second.id);
      await advance(1800);
      expect(traveler().currentActionState, 'fade_to_black');
      await advance(800);
      expect(traveler().activeScenarioId.value, 'city');
      expect(traveler().currentActionState, 'fade_from_black');
      await advance(800);
      expect(traveler().currentActionState, 'eating');
      expect(
        (traveler().hunger, traveler().energy, traveler().happiness),
        (100, 75, 85),
      );
      expect(
        game.state.terminalLogs.where((m) => m.startsWith('You fed Alpha')),
        hasLength(1),
      );
      final applied = await result as Applied;
      expect(applied.target, first.id);
      expect(applied.destination.value, 'city');
      await advance(3500);
      await storage.flush();
      expect(traveler().currentActionState, 'idle');
      expect(game.state.activeKaiju!.toJson(), second.toJson());
      expect(
        storage.readGame(now: tester.binding.clock.now())!.toJson(),
        game.state.toJson(),
      );
    },
  );
}
