import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/age_phase.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_user_action_executor.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/plugins/models/action_plugin_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => PluginRegistry().loadBundledPocManifest());
  final now = DateTime.utc(2026);
  final kaiju = KaijuInstance(
    id: 'one',
    kaijuType: 'godzilla',
    nickname: 'Kai',
    lastInteractionTimestamp: now,
  );
  final registry = PluginRegistry();

  List<String> allowed(KaijuInstance k) => [
    for (final action in registry.getEnabledUserActions(kaijuPhase: k.agePhase))
      if (GenericUserActionExecutor.execute(
        currentKaiju: k,
        config: action,
        triggeredAt: now,
      ).success)
        action.id,
  ];

  test(
    'only a matching primary recovery qualifies, including at multiple zeros',
    () {
      expect(allowed(kaiju.copyWith(hunger: 0)), ['eat']);
      expect(allowed(kaiju.copyWith(energy: 0)), ['sleep']);
      expect(allowed(kaiju.copyWith(happiness: 0)), ['play']);
      expect(allowed(kaiju.copyWith(hunger: 0, happiness: 0)), ['eat', 'play']);
      expect(allowed(kaiju.copyWith(hunger: 0, energy: 0, happiness: 0)), [
        'eat',
        'sleep',
      ]);
      expect(allowed(kaiju.copyWith(hunger: 1, happiness: 1)), [
        'eat',
        'sleep',
        'play',
      ]);
      expect(allowed(kaiju.copyWith(energy: 1)), ['eat', 'sleep']);
    },
  );

  test('Sleep can supply the Energy needed to repair empty Joy', () {
    final tired = kaiju.copyWith(energy: 14, happiness: 0);
    expect(allowed(tired), ['sleep']);
    final sleeping = tired.copyWith(currentActionState: 'sleeping');
    expect(allowed(sleeping), isEmpty);
    expect(allowed(sleeping.copyWith(energy: 15)), ['play']);
  });

  test('custom recovery roles and Play prerequisites follow plugin data', () {
    const rest = ActionPluginConfig(
      id: 'nap',
      displayName: 'Nap',
      actionType: ActionType.userTriggered,
      targetScenarioId: 'default_room',
      parameters: {'recovery_stat': 'energy', 'animation_sequence': 'sleeping'},
    );
    const play = ActionPluginConfig(
      id: 'fetch',
      displayName: 'Fetch',
      actionType: ActionType.userTriggered,
      targetScenarioId: 'default_room',
      parameters: {
        'recovery_stat': 'happiness',
        'happiness_delta': 1,
        'min_energy': 25,
      },
    );
    bool canRest(int energy) =>
        GenericUserActionExecutor.execute(
          currentKaiju: kaiju.copyWith(energy: energy, happiness: 0),
          availableActions: [rest, play],
          config: rest,
          triggeredAt: now,
        ).success;
    expect(canRest(24), isTrue);
    expect(canRest(25), isFalse);
  });

  test('reports actual capped changes and a full meter', () {
    final eat =
        registry.getEnabledUserActions(kaijuPhase: AgePhase.child).first;
    final result = GenericUserActionExecutor.execute(
      currentKaiju: kaiju.copyWith(energy: 2, happiness: 100),
      config: eat,
      triggeredAt: now,
    );
    expect(result.message, 'You fed Kai. Fullness +20%, Energy -2%, Joy 0%.');
  });
}
