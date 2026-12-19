import 'terminal_log.dart';
import '../plugins/models/sleep_config.dart';
import '../models/game_state.dart';
import '../models/boot_message.dart';
import '../models/kaiju_state.dart';
import '../plugins/models/action_plugin_config.dart';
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
    ownedKaijus: List.unmodifiable(decayedKaijus),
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
    ownedKaijus: List.unmodifiable(
      ownedKaijus.map(
        (existing) => existing.id == specimen.id ? specimen : existing,
      ),
    ),
  );

  GameState applyAction(
    KaijuInstance kaiju,
    ActionResult result,
    DateTime now,
  ) {
    final logs = logsWith(result.message);
    if (!result.success) return copyWith(terminalLogs: logs);
    final updatedKaiju = kaiju.copyWith(
      hunger: kaiju.hunger + result.hungerDelta,
      energy: kaiju.energy + result.energyDelta,
      happiness: kaiju.happiness + result.happinessDelta,
      currentActionState: result.animationSequence,
      sleepCheckpoint:
          result.animationSequence == 'sleeping'
              ? now.add(result.duration)
              : null,
      actionRevision: kaiju.actionRevision + 1,
      activeScenarioId: result.targetScenarioId,
      lastInteractionTimestamp: now,
    );

    return replaceSpecimen(
      updatedKaiju,
    ).copyWith(credits: credits + result.creditsEarned, terminalLogs: logs);
  }
}
