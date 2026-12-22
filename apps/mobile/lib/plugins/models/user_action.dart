import '../../models/age_phase.dart';
import '../../models/core_stats.dart';
import '../../models/identifiers.dart';
import 'action_plugin_config.dart';
import 'manifest_fields.dart';
import 'sleep_config.dart';
import 'travel_timing.dart';

final class UserAction {
  final ActionKey key;
  final ScenarioKey destination;
  final String displayName;
  final String? icon;
  final String animation;
  final String successMessage;
  final String? lowEnergyMessage;
  final CoreStat? recoveryStat;
  final int minimumEnergy;
  final StatDelta delta;
  final Duration duration;
  final SleepConfig? sleep;
  final TravelTiming travel;
  final List<String> blockers;
  final AgePhase? _min;
  final AgePhase? _max;
  final bool _requiresFurniture;

  bool eligible(AgePhase phase) =>
      !_requiresFurniture &&
      (_min == null || phase.index >= _min.index) &&
      (_max == null || phase.index <= _max.index);

  factory UserAction.decode(ActionPluginConfig config) {
    if (config.actionType != ActionType.userTriggered) {
      throw const FormatException('action_type must be USER_TRIGGERED');
    }
    final fields = config.parameters;
    return decodeAt('parameters', () {
      final target = fields.optional<String>('scenario_id');
      if (target != null && target != config.targetScenarioId) {
        throw const FormatException(
          'scenario_id conflicts with target_scenario_id',
        );
      }
      final stat = fields.optional<String>('recovery_stat');
      final role = CoreStat.values.where((s) => s.name == stat).firstOrNull;
      if (stat != null && role == null) {
        throw const FormatException('recovery_stat is unknown');
      }
      final animation = fields.optional<String>('animation_sequence') ?? 'idle';
      if (fields.integer('credit_reward') != 0) {
        throw const FormatException('credit_reward unavailable offline');
      }
      return UserAction._(config, fields, role, animation);
    });
  }

  UserAction._(
    ActionPluginConfig config,
    Map<String, Object?> p,
    this.recoveryStat,
    this.animation,
  ) : key = ActionKey(config.id),
      destination = ScenarioKey(config.targetScenarioId),
      displayName = config.displayName,
      _min = config.minAgePhase,
      _max = config.maxAgePhase,
      _requiresFurniture = config.requiredFurniture.isNotEmpty,
      blockers = List.unmodifiable(config.blockingConditions),
      icon = p.optional<String>('icon'),
      minimumEnergy = p.integer('min_energy'),
      delta = (
        hunger: p.integer('hunger_delta'),
        energy: p.integer('energy_delta'),
        happiness: p.integer('happiness_delta'),
      ),
      sleep = animation == 'sleeping' ? SleepConfig.fromParameters(p) : null,
      duration = Duration(
        milliseconds: p.integer('duration_ms', fallback: 3000),
      ),
      travel = TravelTiming.fromParameters(p),
      lowEnergyMessage = p.optional<String>('low_energy_message'),
      successMessage =
          p.optional<String>('success_message') ??
          '> Executed ${config.displayName} on {nickname}.';
}
