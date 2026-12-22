import '../../models/identifiers.dart';
import 'package:flutter/foundation.dart';
import '../../models/age_phase.dart';
import 'manifest_fields.dart';

enum ActionType { userTriggered, autonomous, minigame }

@immutable
class ActionPluginConfig {
  final String id;
  final BundleId? pluginId;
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
    AgePhase? age(String key) {
      final raw = json.optional<String>(key);
      if (raw == null) return null;
      return AgePhaseName.fromString(raw) ??
          (throw FormatException('$key is unknown'));
    }

    final min = age('min_age_phase');
    final max = age('max_age_phase');
    if (min != null && max != null && min.index > max.index) {
      throw const FormatException('min_age_phase exceeds max_age_phase');
    }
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
      pluginId: json.bundleId,
      displayName: json.displayName,
      actionType: _parseActionType(json.optional<String>('action_type')),
      isEnabled: json.enabled,
      validFrom: json.date('valid_from'),
      validUntil: json.date('valid_until'),
      targetScenarioId:
          json.optional<String>('target_scenario_id') ?? 'default_room',
      minAgePhase: min,
      maxAgePhase: max,
      requiredFurniture: List<String>.unmodifiable(furniture),
      priority: json.integer('priority', fallback: 50),
      blockingConditions: List.unmodifiable(parsedBlocking),
      parameters: json.fields('parameters'),
    );
  }
}
