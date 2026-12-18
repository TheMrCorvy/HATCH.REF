import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'manifest_fields.dart';

@immutable
class ScenarioLayerConfig {
  final String spriteAssetOrUrl;
  final Vector2 position;
  final Vector2 size;
  final int priority;

  const ScenarioLayerConfig({
    required this.spriteAssetOrUrl,
    required this.position,
    required this.size,
    required this.priority,
  });

  factory ScenarioLayerConfig.fromJson(Map<String, Object?> json) {
    return ScenarioLayerConfig(
      spriteAssetOrUrl: json.optional<String>('sprite') ?? '',
      position: Vector2(
        json.decimal('x', fallback: 0.0),
        json.decimal('y', fallback: 0.0),
      ),
      size: Vector2(
        json.decimal('w', fallback: 256.0),
        json.decimal('h', fallback: 256.0),
      ),
      priority: json.integer('priority', fallback: 0),
    );
  }
}

@immutable
class ScenarioPluginConfig {
  final String id;
  final String? pluginId;
  final String displayName;
  final bool isEnabled;
  final Vector2 kaijuAnchorPoint;
  final List<ScenarioLayerConfig> layers;
  final Map<String, Object?> parameters;

  const ScenarioPluginConfig({
    required this.id,
    this.pluginId,
    required this.displayName,
    this.isEnabled = true,
    required this.kaijuAnchorPoint,
    this.layers = const [],
    this.parameters = const {},
  });

  factory ScenarioPluginConfig.fromJson(Map<String, Object?> json) {
    final anchorMap = json.fields('kaiju_anchor_point');

    return ScenarioPluginConfig(
      id: json.identifier,
      pluginId: json.optional<String>('plugin_id'),
      displayName: json.displayName,
      isEnabled: json.enabled,
      kaijuAnchorPoint: Vector2(
        anchorMap.decimal('x', fallback: 128.0),
        anchorMap.decimal('y', fallback: 148.0),
      ),
      layers: json.records('layers', ScenarioLayerConfig.fromJson),
      parameters: json.fields('parameters'),
    );
  }
}
