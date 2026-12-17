import 'package:flutter/foundation.dart';
import '../../models/age_phase.dart';
import '../../models/kaiju_state.dart';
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

    for (final condition in config.blockingConditions) {
      if (kaiju.statusFlags[condition] == true) return false;
    }

    final minEnergy = (config.parameters['min_energy'] as num?)?.toInt() ?? 0;
    if (kaiju.energy < minEnergy) return false;

    final requiredFlag = config.parameters['required_status_flag'] as String?;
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
    final maxShiftHrs = (params['max_shift_hours'] as num?)?.toDouble() ?? 8.0;
    final elapsedHours = endTime.difference(startTime).inMinutes / 60.0;
    final actualHours = elapsedHours.clamp(0.0, maxShiftHrs);

    final bountyPerHr = (params['bounty_per_hour'] as num?)?.toDouble() ?? 0.0;
    final hungerRatePerHr =
        (params['hunger_per_hour'] as num?)?.toDouble() ?? 0.0;
    final energyRatePerHr =
        (params['energy_per_hour'] as num?)?.toDouble() ?? 0.0;
    final happinessRatePerHr =
        (params['happiness_per_hour'] as num?)?.toDouble() ?? 0.0;

    final intel = kaiju.extendedStats['intel'] ?? 0;
    final intelScale =
        (params['intel_bounty_scale'] as num?)?.toDouble() ?? 0.0;
    final effectiveBounty = bountyPerHr * (1.0 + (intel * intelScale));

    final credits = (actualHours * effectiveBounty).round();
    final hungerDelta = (actualHours * hungerRatePerHr).round();
    final energyDelta = (actualHours * energyRatePerHr).round();
    final happinessDelta = (actualHours * happinessRatePerHr).round();

    final Map<String, int> extDeltas = {};
    final rawExtRates =
        params['extended_stat_rates_per_hour'] as Map<String, dynamic>?;
    if (rawExtRates != null) {
      rawExtRates.forEach((statKey, rateVal) {
        extDeltas[statKey] =
            (actualHours * (rateVal as num).toDouble()).round();
      });
    }

    final template = (params['summary_template'] as String?) ??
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
