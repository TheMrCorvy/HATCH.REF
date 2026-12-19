import '../../models/kaiju_state.dart';
import 'action_requirements.dart';
import 'action_message.dart';
import '../plugin_registry.dart';
import '../models/sleep_config.dart';
import '../models/manifest_fields.dart';
import '../models/action_plugin_config.dart';

class GenericUserActionExecutor {
  static ActionResult execute({
    required KaijuInstance currentKaiju,
    required ActionPluginConfig config,
    required DateTime triggeredAt,
    Iterable<ActionPluginConfig>? availableActions,
  }) {
    final params = config.parameters;

    ActionResult reject(String message) => ActionResult(
      success: false,
      message: message.replaceAll('{nickname}', currentKaiju.nickname),
      animationSequence: 'idle',
      targetScenarioId: currentKaiju.activeScenarioId,
      duration: Duration.zero,
    );

    final reason = config.blockReason(
      currentKaiju,
      availableActions ??
          PluginRegistry().getEnabledUserActions(
            kaijuPhase: currentKaiju.agePhase,
          ),
    );
    if (reason != null) return reject(reason);

    final hungerDelta = params.integer('hunger_delta');
    final sleep =
        config.animation == 'sleeping'
            ? SleepConfig.fromParameters(params)
            : null;
    final energyDelta =
        sleep == null
            ? params.integer('energy_delta')
            : (currentKaiju.energy == 0 ? 1 : 0);
    final happinessDelta = params.integer('happiness_delta');
    final creditReward = params.integer('credit_reward');
    final animationSeq = config.animation;
    final durationMs = params.integer('duration_ms', fallback: 3000);
    final targetScenario =
        params.optional<String>('scenario_id') ?? config.targetScenarioId;

    final rawMessage =
        params.optional<String>('success_message') ??
        '> Executed ${config.displayName} on ${currentKaiju.nickname}.';

    return ActionResult(
      success: true,
      message: actionMessage(
        rawMessage,
        currentKaiju,
        hungerDelta: hungerDelta,
        energyDelta: energyDelta,
        happinessDelta: happinessDelta,
      ),
      hungerDelta: hungerDelta,
      energyDelta: energyDelta,
      happinessDelta: happinessDelta,
      creditsEarned: creditReward,
      animationSequence: animationSeq,
      targetScenarioId: targetScenario,
      duration: sleep?.entry ?? Duration(milliseconds: durationMs),
    );
  }
}
