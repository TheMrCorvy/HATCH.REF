import 'package:flutter/foundation.dart';
import '../../models/age_phase.dart';
import '../../models/kaiju_state.dart';
import 'action_requirements.dart';
import '../models/manifest_fields.dart';
import '../models/action_plugin_config.dart';

@immutable
class AutonomousExecutionResult {
  final int creditsEarned;
  final int hungerDelta;
  final int energyDelta;
  final int happinessDelta;
  final Map<String, int> extendedStatDeltas;
  final String statusSummary;
  final String? overrideScenarioId;

  const AutonomousExecutionResult({
    this.creditsEarned = 0,
    this.hungerDelta = 0,
    this.energyDelta = 0,
    this.happinessDelta = 0,
    this.extendedStatDeltas = const {},
    required this.statusSummary,
    this.overrideScenarioId,
  });
}

class GenericAutonomousEvaluator {
  static bool shouldTrigger({
    required KaijuInstance kaiju,
    required AgePhase currentPhase,
    required List<String> placedFurnitureIds,
    required ActionPluginConfig config,
  }) {
    if (!config.isEnabled) return false;
    if (!config.isAgeEligible(currentPhase)) return false;
    if (!config.hasRequiredFurniture(placedFurnitureIds)) return false;

    if (config.activeBlocker(kaiju) != null || !config.hasEnoughEnergy(kaiju)) {
      return false;
    }

    final requiredFlag = config.parameters.optional<String>(
      'required_status_flag',
    );
    if (requiredFlag != null && kaiju.statusFlags[requiredFlag] != true) {
      return false;
    }

    return true;
  }

  static AutonomousExecutionResult computeElapsedProgress({
    required KaijuInstance kaiju,
    required DateTime startTime,
    required DateTime endTime,
    required ActionPluginConfig config,
  }) {
    final params = config.parameters;
    final maxShiftHrs = params.decimal('max_shift_hours', fallback: 8.0);
    final elapsedHours = endTime.difference(startTime).inMinutes / 60.0;
    final actualHours = elapsedHours.clamp(0.0, maxShiftHrs);

    final bountyPerHr = params.decimal('bounty_per_hour');
    final hungerRatePerHr = params.decimal('hunger_per_hour');
    final energyRatePerHr = params.decimal('energy_per_hour');
    final happinessRatePerHr = params.decimal('happiness_per_hour');

    final intel = kaiju.extendedStats['intel'] ?? 0;
    final intelScale = params.decimal('intel_bounty_scale');
    final effectiveBounty = bountyPerHr * (1.0 + (intel * intelScale));

    final credits = (actualHours * effectiveBounty).round();
    final hungerDelta = (actualHours * hungerRatePerHr).round();
    final energyDelta = (actualHours * energyRatePerHr).round();
    final happinessDelta = (actualHours * happinessRatePerHr).round();

    final extDeltas = params
        .numbers('extended_stat_rates_per_hour')
        .map((stat, rate) => MapEntry(stat, (actualHours * rate).round()));

    final template =
        params.optional<String>('summary_template') ??
        '> [AUTO] {nickname} completed ${config.displayName} ({hours}h).';

    return AutonomousExecutionResult(
      creditsEarned: credits,
      hungerDelta: hungerDelta,
      energyDelta: energyDelta,
      happinessDelta: happinessDelta,
      extendedStatDeltas: extDeltas,
      statusSummary: template
          .replaceAll('{nickname}', kaiju.nickname)
          .replaceAll('{hours}', actualHours.toStringAsFixed(1))
          .replaceAll('{credits}', credits.toString()),
      overrideScenarioId: config.targetScenarioId,
    );
  }
}
