import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tamagotchi_mobile/engines/action_engine.dart';
import 'package:tamagotchi_mobile/models/game_state.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/purchase.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_user_action_executor.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/adoption.dart';
import 'package:tamagotchi_mobile/state/game_transitions.dart';
import 'fixtures.dart';

typedef Row = Map<String, Object?>;

Row decodePlan(String input) {
  final bytes = base64Url.decode(base64Url.normalize(input));
  return jsonDecode(utf8.decode(bytes)) as Row;
}

List<Row> simulate(PluginSnapshot plugins, Row config) {
  final scope = ProviderContainer();
  final adoption = Adoption(
    scope.read(adoptionProvider).catalog,
    nameFor: (_) => 'Kai',
  );
  scope.dispose();
  var now = startTime;
  var game = (fixture(config['scenario']! as String) ?? GameState()).copyWith(
    credits: config['credits'] as int?,
  );
  final history = <Row>[];

  void record(String step, String result) {
    final k = game.activeKaiju;
    history.add({
      'step': step,
      'result': result,
      'now': now.toIso8601String(),
      'credits': game.credits,
      'owned': game.ownedKaijus.length,
      'active': k?.id.value,
      'scene': k?.activeScenarioId.value,
      'energy': k?.energy,
      'hunger': k?.hunger,
      'happiness': k?.happiness,
      'sleeping': k?.isSleeping,
    });
  }

  String apply(String step) {
    final seconds = int.tryParse(step);
    if (seconds != null) {
      now = now.add(Duration(seconds: seconds));
      game = restoreGame(game, null, now, sleep: plugins.sleepConfig);
      return 'offline';
    }
    if (step.startsWith('buy:')) {
      final purchase = adoption.buy(
        game,
        CatalogItemId(step.substring(4)),
        now,
      );
      game = purchase.next;
      return switch (purchase.outcome) {
        Purchased() => 'purchased',
        InsufficientFunds() => 'insufficientFunds',
        UnknownItem() => throw ArgumentError(step),
      };
    }
    final key = ActionKey(step);
    if (!plugins.actions.containsKey(key)) {
      throw ArgumentError('Unknown action $step');
    }
    final k = game.activeKaiju;
    if (k == null) return 'noCompanion';
    final decision = resolveCare(target: k, key: key, snapshot: plugins);
    if (decision is Blocked) return decision.cause.name;
    if (decision is TravelTo) {
      game = game.replaceSpecimen(
        k.copyWith(activeScenarioId: decision.destination),
      );
    }
    final action = (decision as AcceptedCare).action;
    final effect = GenericUserActionExecutor.execute(
      target: game.companion(k.id),
      action: action,
    );
    game = game.applyAction(target: k.id, effect: effect, now: now).next;
    return 'applied';
  }

  record('initial', 'loaded');
  for (var i = 0; i < (config['repeat']! as int); i++) {
    for (final step in (config['steps']! as List<Object?>).cast<String>()) {
      record(step, apply(step));
    }
  }
  return history;
}
