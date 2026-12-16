import '../../models/kaiju_state.dart';
import '../models/action_plugin_config.dart';

class GenericUserActionExecutor {
  static ActionResult execute({
    required KaijuInstance currentKaiju,
    required ActionPluginConfig config,
    required DateTime triggeredAt,
  }) {
    final params = config.parameters;

    // 1. Check blocking status flags (e.g. 'is_exhausted' in Milestone 1.2+, 'is_sick' in Phase 3+)
    for (final condition in config.blockingConditions) {
      if (currentKaiju.statusFlags[condition] == true) {
        return ActionResult(
          success: false,
          message:
              '> [ALERT] ${currentKaiju.nickname} cannot perform ${config.displayName} ($condition).',
          animationSequence: 'idle',
          targetScenarioId: currentKaiju.activeScenarioId,
          duration: Duration.zero,
        );
      }
    }

    // 2. Check minimum energy prerequisite if configured (e.g. min_energy: 15 for play)
    final minEnergy = (params['min_energy'] as num?)?.toInt() ?? 0;
    if (currentKaiju.energy < minEnergy) {
      final alertMsg = (params['low_energy_message'] as String?) ??
          '> [ALERT] ${currentKaiju.nickname} is too exhausted to ${config.displayName.toLowerCase()}! Needs dormancy.';
      return ActionResult(
        success: false,
        message: alertMsg.replaceAll('{nickname}', currentKaiju.nickname),
        animationSequence: 'idle',
        targetScenarioId: currentKaiju.activeScenarioId,
        duration: Duration.zero,
      );
    }

    // 3. Read stat & credit deltas from JSON parameters
    final hungerDelta = (params['hunger_delta'] as num?)?.toInt() ?? 0;
    final energyDelta = (params['energy_delta'] as num?)?.toInt() ?? 0;
    final happinessDelta = (params['happiness_delta'] as num?)?.toInt() ?? 0;
    final creditReward = (params['credit_reward'] as num?)?.toInt() ?? 0;
    final animationSeq = (params['animation_sequence'] as String?) ?? 'idle';
    final durationMs = (params['duration_ms'] as num?)?.toInt() ?? 3000;
    final targetScenario =
        (params['scenario_id'] as String?) ?? config.targetScenarioId;

    final rawMessage = (params['success_message'] as String?) ??
        '> Executed ${config.displayName} on ${currentKaiju.nickname}.';

    return ActionResult(
      success: true,
      message: rawMessage.replaceAll('{nickname}', currentKaiju.nickname),
      hungerDelta: hungerDelta,
      energyDelta: energyDelta,
      happinessDelta: happinessDelta,
      creditsEarned: creditReward,
      animationSequence: animationSeq,
      targetScenarioId: targetScenario,
      duration: Duration(milliseconds: durationMs),
    );
  }
}
