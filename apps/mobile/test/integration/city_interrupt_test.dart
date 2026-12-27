import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/app.dart';
import 'package:tamagotchi_mobile/core/dither_engine/dithered_viewport.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_button.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';
import 'package:tamagotchi_mobile/state/wall_clock.dart';

void main() {
  testWidgets(
    'care and tabs interrupt city animation without rolling back care',
    (tester) async {
      final now = tester.binding.clock.now;
      final storage = OfflineStorageService();
      final kai = KaijuInstance(
        id: const KaijuId('A'),
        nickname: 'Kai',
        kaijuType: const KaijuTypeKey('pipscale'),
        activeScenarioId: const ScenarioKey('city'),
        lastInteractionTimestamp: now(),
      );
      await storage.writeGame(
        GameState(activeKaijuId: kai.id, ownedKaijus: [kai]),
      );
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
      Future<void> tap(String text) async {
        await tester.tap(find.text(text));
        await tester.pump();
      }

      DitheredViewport scene() => tester.widget(find.byType(DitheredViewport));
      KaijuInstance active() => scope.read(gameStateProvider).activeKaiju!;
      bool enabled(String label) =>
          tester
              .widget<RetroButton>(
                find.ancestor(
                  of: find.text(label),
                  matching: find.byType(RetroButton),
                ),
              )
              .onPressed !=
          null;

      await tap('EAT');
      expect(active().hunger, 100);
      expect(enabled('EAT'), isFalse);
      expect(enabled('PLAY'), isTrue);
      expect(scene().transitionDurationMs, 3500);
      await tester.pump(const Duration(milliseconds: 1400));
      await tap('PLAY');
      expect(active().happiness, 100);
      expect(enabled('PLAY'), isFalse);
      expect(enabled('EAT'), isTrue);
      expect(scene().action, 'playing');
      expect(scene().transitionDurationMs, 3000);
      // The interrupted meal's old reset would fall inside this interval.
      await tester.pump(const Duration(milliseconds: 2200));
      expect(scene().action, 'playing');
      final timeline = scene().city;
      final energy = active().energy;
      expect(energy, 55);
      await tap('[SHOP]');
      expect(active().currentActionState, 'idle');
      await tap('[ROOM]');
      expect(scene().city, same(timeline));
      expect(scene().action, 'idle');
      expect(active().energy, energy);

      await tap('PLAY');
      expect(scene().action, 'idle');
      expect(active().energy, energy);
      await tap('EAT');
      expect(scene().action, 'eating');
      expect(active().energy, energy - 5);
      expect(enabled('EAT'), isFalse);
      expect(enabled('PLAY'), isFalse);
      await tap('SLEEP');
      expect(scene().action, 'walking_out');
      await tester.pump(const Duration(milliseconds: 2200));
      expect(scene().action, 'fade_to_black');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump(const Duration(milliseconds: 800));
      expect(scene().action, 'closing_door');
      await tester.pump(const Duration(milliseconds: 1200));
      expect(scene().action, 'sleeping');
      await tap('[SHOP]');
      expect(active().isSleeping, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
