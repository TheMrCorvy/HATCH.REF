import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/app.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_button.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';
import 'package:tamagotchi_mobile/state/wall_clock.dart';

void main() {
  testWidgets('full meters disable actions until live decay unlocks each one', (
    tester,
  ) async {
    final now = tester.binding.clock.now;
    final storage = OfflineStorageService();
    final k = KaijuInstance(
      id: const KaijuId('A'),
      kaijuType: const KaijuTypeKey('pipscale'),
      nickname: 'Kai',
      lastInteractionTimestamp: now(),
      hunger: 100,
      happiness: 100,
      energy: 100,
      currentActionState: 'sleeping',
      sleepCheckpoint: now(),
    );
    await storage.writeGame(GameState(ownedKaijus: [k]));
    final registry = await PluginRegistry().loadBundledManifest();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pluginRegistryProvider.overrideWithValue(registry),
          offlineStorageProvider.overrideWithValue(storage),
          wallClockProvider.overrideWithValue(now),
        ],
        child: const UnixTamagotchiApp(useGoogleFontsNetwork: false),
      ),
    );
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(UnixTamagotchiApp)),
      listen: false,
    );
    KaijuInstance active() => scope.read(gameStateProvider).activeKaiju!;
    const buttons = ['PLAY', 'EAT', 'SLEEP'];
    List<String> enabled() => [
      for (final label in buttons)
        if (tester
                .widget<RetroButton>(
                  find.ancestor(
                    of: find.text(label),
                    matching: find.byType(RetroButton),
                  ),
                )
                .onPressed !=
            null)
          label,
    ];

    await tester.pump();
    expect(active().currentActionState, 'idle');
    expect(active().sleepCheckpoint, isNull);
    expect(enabled(), isEmpty);
    for (final label in buttons) {
      await tester.tap(find.text(label));
      await tester.pump();
    }
    expect(active().activeScenarioId.value, 'main_room');
    expect(active().currentActionState, 'idle');
    await tester.pump(const Duration(minutes: 4));
    expect(enabled(), isEmpty);
    await tester.pump(const Duration(minutes: 1));
    expect(enabled(), ['PLAY']);
    expect(active().happiness, 99);
    await tester.pump(const Duration(minutes: 1));
    expect(enabled(), ['PLAY', 'EAT']);
    expect(active().hunger, 99);
    await tester.pump(const Duration(minutes: 2));
    expect(enabled(), buttons);
    expect(active().energy, 99);
    expect(tester.takeException(), isNull);
  });
}
