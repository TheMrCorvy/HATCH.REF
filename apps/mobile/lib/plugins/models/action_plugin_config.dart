import 'package:flutter/foundation.dart';
import '../../models/age_phase.dart';

enum ActionType { userTriggered, autonomous, minigame }

@immutable
class ActionPluginConfig {
  final String id;
  final String? pluginId;
  final String displayName;
  final ActionType actionType;
  final bool isEnabled;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final String targetScenarioId;
  final AgePhase? minAgePhase;
  final AgePhase? maxAgePhase;
  final List<String> requiredFurniture;
  final int priority;
  final List<String> blockingConditions;
  final Map<String, dynamic> parameters;

  const ActionPluginConfig({
    required this.id,
    this.pluginId,
    required this.displayName,
    required this.actionType,
    this.isEnabled = true,
    this.validFrom,
    this.validUntil,
    required this.targetScenarioId,
    this.minAgePhase,
    this.maxAgePhase,
    this.requiredFurniture = const [],
    this.priority = 50,
    this.blockingConditions = const [],
    this.parameters = const {},
  });

  bool isAgeEligible(AgePhase kaijuPhase) {
    final min = minAgePhase;
    final max = maxAgePhase;
    if (min != null && kaijuPhase.index < min.index) return false;
    if (max != null && kaijuPhase.index > max.index) return false;
    return true;
  }

  bool hasRequiredFurniture(List<String> placedFurnitureIds) {
    return requiredFurniture
        .every((reqId) => placedFurnitureIds.contains(reqId));
  }

  static ActionType _parseActionType(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'AUTONOMOUS':
        return ActionType.autonomous;
      case 'MINIGAME':
        return ActionType.minigame;
      case 'USER_TRIGGERED':
      default:
        return ActionType.userTriggered;
    }
  }

  factory ActionPluginConfig.fromJson(Map<String, dynamic> json) {
    final rawBlocking = json['blocking_conditions'] as List?;
    final parsedBlocking = <String>[];
    if (rawBlocking != null) {
      for (final item in rawBlocking) {
        if (item is String) {
          parsedBlocking.add(item);
        } else if (item is Map &&
            item['blocks'] == true &&
            item['condition'] is String) {
          parsedBlocking.add(item['condition'] as String);
        }
      }
    }

    final rawFurniture = json['required_furniture'] as List?;
    return ActionPluginConfig(
      id: json['id'] as String,
      pluginId: json['plugin_id'] as String?,
      displayName: (json['display_name'] as String?) ?? (json['id'] as String),
      actionType: _parseActionType(json['action_type'] as String?),
      isEnabled: json['is_enabled'] != false,
      validFrom: json['valid_from'] != null
          ? DateTime.tryParse(json['valid_from'] as String)
          : null,
      validUntil: json['valid_until'] != null
          ? DateTime.tryParse(json['valid_until'] as String)
          : null,
      targetScenarioId:
          (json['target_scenario_id'] as String?) ?? 'default_room',
      minAgePhase: AgePhaseName.fromString(json['min_age_phase'] as String?),
      maxAgePhase: AgePhaseName.fromString(json['max_age_phase'] as String?),
      requiredFurniture: rawFurniture != null
          ? rawFurniture.map((e) => e.toString()).toList()
          : const [],
      priority: (json['priority'] as num?)?.toInt() ?? 50,
      blockingConditions: parsedBlocking,
      parameters: json['parameters'] is Map
          ? Map<String, dynamic>.from(json['parameters'] as Map)
          : const {},
    );
  }
}

@immutable
class ActionResult {
  final bool success;
  final String message;
  final int hungerDelta;
  final int energyDelta;
  final int happinessDelta;
  final Map<String, int> extendedStatDeltas;
  final int creditsEarned;
  final String animationSequence;
  final String targetScenarioId;
  final Duration duration;

  const ActionResult({
    required this.success,
    required this.message,
    this.hungerDelta = 0,
    this.energyDelta = 0,
    this.happinessDelta = 0,
    this.extendedStatDeltas = const {},
    this.creditsEarned = 0,
    required this.animationSequence,
    required this.targetScenarioId,
    required this.duration,
  });
}
