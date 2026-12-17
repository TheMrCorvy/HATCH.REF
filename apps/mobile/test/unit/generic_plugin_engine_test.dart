import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/age_phase.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_customization_renderer.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_user_action_executor.dart';
import 'package:tamagotchi_mobile/plugins/models/customization_plugin_config.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PluginRegistry & GenericUserActionExecutor', () {
    setUp(() async {
      await PluginRegistry().loadBundledPocManifest();
    });

    test('loads eat, sleep, play actions and 4 palettes from bundled manifest',
        () {
      final actions = PluginRegistry().getEnabledUserActions(
        kaijuPhase: AgePhase.child,
      );
      expect(actions.map((a) => a.id).toList(), ['eat', 'sleep', 'play']);

      final palettes = PluginRegistry()
          .getCustomizationsByCategory(CustomizationCategory.palette);
      expect(palettes.length, 4);
    });

    test('executes eat action with +25 hunger, -5 energy, +5 happiness', () {
      final eatConfig = PluginRegistry()
          .getEnabledUserActions(kaijuPhase: AgePhase.child)
          .firstWhere((a) => a.id == 'eat');
      final kaiju = KaijuInstance(
        id: 'k1',
        kaijuType: 'godzilla',
        nickname: 'CRAZY_DIAMOND_PULSE',
        lastInteractionTimestamp: DateTime(2026, 10, 31),
      );

      final result = GenericUserActionExecutor.execute(
        currentKaiju: kaiju,
        config: eatConfig,
        triggeredAt: DateTime(2026, 10, 31),
      );

      expect(result.success, isTrue);
      expect(result.hungerDelta, 25);
      expect(result.energyDelta, -5);
      expect(result.happinessDelta, 5);
      expect(result.animationSequence, 'eating');
    });

    test('rejects play action when Kaiju energy < 15', () {
      final playConfig = PluginRegistry()
          .getEnabledUserActions(kaijuPhase: AgePhase.child)
          .firstWhere((a) => a.id == 'play');
      final exhaustedKaiju = KaijuInstance(
        id: 'k1',
        kaijuType: 'godzilla',
        nickname: 'CRAZY_DIAMOND_PULSE',
        energy: 10,
        lastInteractionTimestamp: DateTime(2026, 10, 31),
      );

      final result = GenericUserActionExecutor.execute(
        currentKaiju: exhaustedKaiju,
        config: playConfig,
        triggeredAt: DateTime(2026, 10, 31),
      );

      expect(result.success, isFalse);
      expect(
        result.message,
        '> [ALERT] CRAZY_DIAMOND_PULSE is too exhausted to play! Needs dormancy.',
      );
    });

    test('GenericCustomizationRenderer resolves dynamic palette tokens', () {
      final palettes = PluginRegistry()
          .getCustomizationsByCategory(CustomizationCategory.palette);
      final amber = GenericCustomizationRenderer.resolvePalette(
        activePaletteId: 'palette_amber_monitor',
        palettePlugins: palettes,
      );

      expect(amber.id, 'palette_amber_monitor');
      expect(amber.foreground.toARGB32(), 0xFFFFB000);
    });
  });
}
