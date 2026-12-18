import '../../models/kaiju_state.dart';
import 'action_requirements.dart';
import '../models/manifest_fields.dart';
import '../models/action_plugin_config.dart';

class GenericUserActionExecutor {
  static ActionResult execute({
    required KaijuInstance currentKaiju,
    required ActionPluginConfig config,
    required DateTime triggeredAt,
  }) {
    final params = config.parameters;

    ActionResult reject(String message) => ActionResult(
          success: false,
          message: message.replaceAll('{nickname}', currentKaiju.nickname),
          animationSequence: 'idle',
          targetScenarioId: currentKaiju.activeScenarioId,
          duration: Duration.zero,
        );

    final condition = config.activeBlocker(currentKaiju);
    if (condition != null) {
      return reject(
          '> [ALERT] {nickname} cannot perform ${config.displayName} ($condition).');
    }
    if (!config.hasEnoughEnergy(currentKaiju)) {
      return reject(params.optional<String>('low_energy_message') ??
          '> [ALERT] {nickname} is too exhausted to ${config.displayName.toLowerCase()}! Needs dormancy.');
    }

    final hungerDelta = params.integer('hunger_delta');
    final energyDelta = params.integer('energy_delta');
    final happinessDelta = params.integer('happiness_delta');
    final creditReward = params.integer('credit_reward');
    final animationSeq =
        params.optional<String>('animation_sequence') ?? 'idle';
    final durationMs = params.integer('duration_ms', fallback: 3000);
    final targetScenario =
        params.optional<String>('scenario_id') ?? config.targetScenarioId;

    final rawMessage = params.optional<String>('success_message') ??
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
