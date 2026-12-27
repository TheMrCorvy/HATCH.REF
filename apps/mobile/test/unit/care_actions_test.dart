import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/engines/action_engine.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/models/game_state.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_user_action_executor.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/game_transitions.dart';
import '../fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.utc(2026);
  final kaiju = KaijuInstance(
    id: const KaijuId('A'),
    kaijuType: const KaijuTypeKey('pipscale'),
    nickname: 'Kai',
    lastInteractionTimestamp: now,
  );
  late PluginSnapshot snapshot;
  setUpAll(() async {
    snapshot = await PluginRegistry().loadBundledManifest();
  });

  test('1,536 awake cases use matching care and clamp exactly once', () {
    const values = [0, 1, 14, 15, 19, 20, 99, 100];
    for (final h in values) {
      for (final e in values) {
        for (final j in values) {
          final allPositive = h > 0 && e > 0 && j > 0;
          final expected = {
            if (h < 100 && (allPositive || h == 0)) eat: [h + 25, e - 5, j + 5],
            if (e < 100 && (allPositive || e == 0 || j == 0 && e < 15))
              sleep: [h - 10, e == 0 ? 1 : e, j],
            if (j < 100 && (allPositive || j == 0) && e >= 15)
              play: [h - 15, e - 20, j + 30],
          };
          for (final key in [eat, sleep, play]) {
            final reason = '($h, $e, $j) ${key.value}';
            final target = kaiju.copyWith(
              hunger: h,
              energy: e,
              happiness: j,
              activeScenarioId:
                  key == sleep
                      ? const ScenarioKey('main_room')
                      : const ScenarioKey('city'),
            );
            final game = GameState(ownedKaijus: [target]);
            final before = target.toJson();
            final decision = resolveCare(
              target: target,
              key: key,
              snapshot: snapshot,
            );
            final expectedStats = expected[key];
            if (expectedStats == null) {
              expect(decision, isA<Blocked>(), reason: reason);
              expect(target.toJson(), before, reason: reason);
              continue;
            }
            expect(decision, isA<ReadyHere>(), reason: reason);
            final effect = GenericUserActionExecutor.execute(
              target: target,
              action: (decision as ReadyHere).action,
            );
            final (:next, :outcome) = game.applyAction(
              target: target.id,
              effect: effect,
              now: now,
            );
            final actual = next.activeKaiju!;
            expect(
              [actual.hunger, actual.energy, actual.happiness],
              expectedStats.map((v) => v.clamp(0, 100)),
              reason: reason,
            );
            expect(next.credits, 240, reason: reason);
            expect(outcome.actual, (
              hunger: actual.hunger - h,
              energy: actual.energy - e,
              happiness: actual.happiness - j,
            ), reason: reason);
            expect(target.toJson(), before, reason: reason);
          }
        }
      }
    }
  });
  test('empty Joy needs 15 Energy and sleep cannot be started twice', () {
    final resting = kaiju.copyWith(
      happiness: 0,
      energy: 14,
      currentActionState: 'sleeping',
    );
    for (final key in [eat, sleep, play]) {
      expect(
        resolveCare(target: resting, key: key, snapshot: snapshot),
        isA<Blocked>(),
      );
    }
    expect(
      resolveCare(
        target: resting.copyWith(energy: 15),
        key: play,
        snapshot: snapshot,
      ),
      isA<TravelTo>(),
    );
  });
  test('reports actual capped changes and a full meter', () {
    final k = kaiju.copyWith(
      energy: 2,
      happiness: 100,
      activeScenarioId: const ScenarioKey('city'),
    );
    final result = GameState(ownedKaijus: [k]).applyAction(
      target: k.id,
      now: now,
      effect: GenericUserActionExecutor.execute(
        target: k,
        action: snapshot.actions[eat]!.action,
      ),
    );
    expect(
      result.outcome.message,
      'You fed Kai a nuclear core. Fullness +20%, Energy -2%, Joy 0%.',
    );
  });
}
