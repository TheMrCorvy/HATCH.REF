import '../models/game_state.dart';
import '../models/kaiju_state.dart';
import '../plugins/models/action_plugin_config.dart';
import 'stat_decay_calculator.dart';

GameState restoreGame(GameState? loaded, String? bootMessage, DateTime now) {
  final bootLine = bootMessage != null && bootMessage.isNotEmpty
      ? '> $bootMessage'
      : '> INITIALIZING VIRTUAL HABITAT... TITAN SPECIMEN OBSERVED.';

  if (loaded == null) {
    return GameState(
      terminalLogs: [
        bootLine,
        '> NO ACTIVE SPECIMEN IN HABITAT. ACCESS [02:SHOP] TO ACQUIRE.',
      ],
    );
  }
  final selectedId = loaded.activeKaiju?.id;
  final decayedKaijus = loaded.ownedKaijus.map((k) {
    final isActive = k.id == selectedId;
    return computeElapsedOfflineState(
      kaiju: k.copyWith(currentActionState: 'idle'),
      currentTime: now,
      isActive: isActive,
    );
  }).toList();

  final restored = loaded.copyWith(
    activeKaijuId: selectedId,
    ownedKaijus: List.unmodifiable(decayedKaijus),
  );
  return restored.copyWith(
    terminalLogs: [
      bootLine,
      if (decayedKaijus.isNotEmpty) '> ${restored.activeKaiju!.moodLogMessage}',
    ],
  );
}

extension GameTransitions on GameState {
  List<String> logsWith(String message) {
    final formatted = message.startsWith('>') ? message : '> $message';
    final updated = [...terminalLogs, formatted];
    if (updated.length > 25) {
      return List.unmodifiable(updated.skip(updated.length - 25));
    }
    return List.unmodifiable(updated);
  }

  GameState replaceSpecimen(KaijuInstance specimen) => copyWith(
      ownedKaijus: List.unmodifiable(ownedKaijus.map(
          (existing) => existing.id == specimen.id ? specimen : existing)));

  GameState applyAction(
      KaijuInstance kaiju, ActionResult result, DateTime now) {
    final logs = logsWith(result.message);
    if (!result.success) return copyWith(terminalLogs: logs);
    final updatedKaiju = kaiju.copyWith(
      hunger: kaiju.hunger + result.hungerDelta,
      energy: kaiju.energy + result.energyDelta,
      happiness: kaiju.happiness + result.happinessDelta,
      currentActionState: result.animationSequence,
      actionRevision: kaiju.actionRevision + 1,
      activeScenarioId: result.targetScenarioId,
      lastInteractionTimestamp: now,
    );

    return replaceSpecimen(updatedKaiju)
        .copyWith(credits: credits + result.creditsEarned, terminalLogs: logs);
  }
}
