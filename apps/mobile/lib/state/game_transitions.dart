import '../models/identifiers.dart';
import 'terminal_log.dart';
import '../plugins/models/sleep_config.dart';
import '../models/game_state.dart';
import '../models/boot_message.dart';
import '../models/kaiju_state.dart';
import '../models/care_outcome.dart';
import '../plugins/executors/action_message.dart';
import '../plugins/executors/generic_user_action_executor.dart';
import 'stat_decay_calculator.dart';

GameState restoreGame(
  GameState? loaded,
  String? bootMessage,
  DateTime now, {
  SleepConfig sleep = const SleepConfig(),
}) {
  final bootLine =
      bootMessage != null && bootMessage.isNotEmpty
          ? bootMessage
          : defaultBootMessage;

  if (loaded == null) {
    return GameState(
      terminalLogs: [bootLine, 'Choose your first kaiju in the shop.'],
    );
  }
  final selectedId = loaded.activeKaiju?.id;
  final decayedKaijus =
      loaded.ownedKaijus.map((k) {
        final isActive = k.id == selectedId;
        return computeElapsedOfflineState(
          kaiju: k.isSleeping ? k : k.copyWith(currentActionState: 'idle'),
          sleep: sleep,
          currentTime: now,
          isActive: isActive,
        );
      }).toList();

  final restored = loaded.copyWith(
    activeKaijuId: selectedId,
    ownedKaijus: decayedKaijus,
  );
  return restored.copyWith(
    terminalLogs: [
      bootLine,
      if (decayedKaijus.isNotEmpty) restored.activeKaiju!.moodLogMessage,
    ],
  );
}

extension GameTransitions on GameState {
  GameState replaceSpecimen(KaijuInstance specimen) => copyWith(
    ownedKaijus: [
      for (final existing in ownedKaijus)
        existing.id == specimen.id ? specimen : existing,
    ],
  );

  KaijuInstance companion(KaijuId id) =>
      ownedKaijus.firstWhere((k) => k.id == id);

  ({GameState next, Applied outcome}) applyAction({
    required KaijuId target,
    required CareEffect effect,
    required DateTime now,
  }) {
    final kaiju = companion(target);
    final (:after, :actual) = kaiju.stats.apply(effect.requested);
    final message = actionMessage(
      effect.messageTemplate,
      kaiju.nickname,
      requested: effect.requested,
      actual: actual,
    );
    final (animation, checkpoint) = switch (effect.presentation) {
      Transient(:final animation) => (animation, null),
      Sleeping(:final config) => ('sleeping', now.add(config.entry)),
    };
    final updated = kaiju.copyWith(
      hunger: after.hunger,
      energy: after.energy,
      happiness: after.happiness,
      currentActionState: animation,
      sleepCheckpoint: checkpoint,
      actionRevision: kaiju.actionRevision + 1,
      lastInteractionTimestamp: now,
    );
    return (
      next: replaceSpecimen(updated).copyWith(terminalLogs: logsWith(message)),
      outcome: Applied(
        target: target,
        actual: actual,
        destination: updated.activeScenarioId,
        message: message,
      ),
    );
  }
}
