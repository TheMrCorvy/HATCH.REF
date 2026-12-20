import 'package:flutter/foundation.dart';
import '../../models/age_phase.dart';
import 'manifest_fields.dart';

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
  final Map<String, Object?> parameters;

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
    return requiredFurniture.every(
      (reqId) => placedFurnitureIds.contains(reqId),
    );
  }

  ActionPluginConfig copyWith({String? targetScenarioId}) => ActionPluginConfig(
    id: id,
    pluginId: pluginId,
    displayName: displayName,
    actionType: actionType,
    isEnabled: isEnabled,
    validFrom: validFrom,
    validUntil: validUntil,
    targetScenarioId: targetScenarioId ?? this.targetScenarioId,
    minAgePhase: minAgePhase,
    maxAgePhase: maxAgePhase,
    requiredFurniture: requiredFurniture,
    priority: priority,
    blockingConditions: blockingConditions,
    parameters: parameters,
  );

  static ActionType _parseActionType(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'AUTONOMOUS':
        return ActionType.autonomous;
      case 'MINIGAME':
        return ActionType.minigame;
      case 'USER_TRIGGERED':
      case null:
        return ActionType.userTriggered;
      default:
        throw FormatException('Unknown action type: $raw');
    }
  }

  factory ActionPluginConfig.fromJson(Map<String, Object?> json) {
    final parsedBlocking = <String>[];
    for (final item in json.items('blocking_conditions')) {
      if (item is String) {
        parsedBlocking.add(item);
      } else {
        final rule = manifestObject(item, 'blocking_conditions');
        if (rule.optional<bool>('blocks') == true) {
          parsedBlocking.add(
            rule.optional<String>('condition') ??
                (throw const FormatException('Missing blocking condition')),
          );
        }
      }
    }
    final furniture = json.items('required_furniture');
    if (furniture.any((item) => item is! String)) {
      throw const FormatException('Expected furniture IDs');
    }
    return ActionPluginConfig(
      id: json.identifier,
      pluginId: json.optional<String>('plugin_id'),
      displayName: json.displayName,
      actionType: _parseActionType(json.optional<String>('action_type')),
      isEnabled: json.enabled,
      validFrom: json.date('valid_from'),
      validUntil: json.date('valid_until'),
      targetScenarioId:
          json.optional<String>('target_scenario_id') ?? 'default_room',
      minAgePhase: AgePhaseName.fromString(
        json.optional<String>('min_age_phase'),
      ),
      maxAgePhase: AgePhaseName.fromString(
        json.optional<String>('max_age_phase'),
      ),
      requiredFurniture: List<String>.unmodifiable(furniture),
      priority: json.integer('priority', fallback: 50),
      blockingConditions: List.unmodifiable(parsedBlocking),
      parameters: json.fields('parameters'),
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
