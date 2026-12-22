import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/engines/action_engine.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_customization_renderer.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_user_action_executor.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import '../fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PluginSnapshot snapshot;
  setUpAll(() async {
    snapshot = await PluginRegistry().loadBundledPocManifest();
  });
  final k = KaijuInstance(
    id: const KaijuId('k1'),
    kaijuType: const KaijuTypeKey('godzilla'),
    nickname: 'Kai',
    lastInteractionTimestamp: DateTime.utc(2026),
  );
  test('both rooms expose the three public actions and four palettes', () {
    for (final room in ['city', 'main_room']) {
      expect(
        visibleActions(
          k.copyWith(activeScenarioId: ScenarioKey(room)),
          snapshot,
        ).map((a) => a.action.key.value),
        ['sleep', 'eat', 'play'],
      );
    }
    expect(snapshot.palettes.length, 4);
  });
  test('Eat requests +25 hunger, -5 energy, +5 happiness', () {
    final decision =
        resolveCare(target: k, key: eat, snapshot: snapshot) as TravelTo;
    final effect = GenericUserActionExecutor.execute(
      target: k,
      action: decision.action,
    );
    expect(effect.requested, (hunger: 25, energy: -5, happiness: 5));
    expect((effect.presentation as Transient).animation, 'eating');
  });
  test('low Energy explains why Play is unavailable', () {
    final reason =
        resolveCare(
              target: k.copyWith(energy: 10),
              key: play,
              snapshot: snapshot,
            )
            as Blocked;
    expect(
      reason.message,
      '> [ALERT] Kai is too exhausted to play! Needs dormancy.',
    );
  });
  test('dynamic palette tokens retain colors', () {
    final amber = GenericCustomizationRenderer.resolvePalette(
      activePaletteId: const PaletteId('palette_amber_monitor'),
      palettePlugins: snapshot.palettes,
    );
    expect(amber.id, 'palette_amber_monitor');
    expect(amber.foreground.toARGB32(), 0xFFFFB000);
  });
}
