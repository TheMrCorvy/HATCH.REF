import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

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

  factory ScenarioLayerConfig.fromJson(Map<String, dynamic> json) {
    return ScenarioLayerConfig(
      spriteAssetOrUrl: (json['sprite'] as String?) ?? '',
      position: Vector2(
        (json['x'] as num?)?.toDouble() ?? 0.0,
        (json['y'] as num?)?.toDouble() ?? 0.0,
      ),
      size: Vector2(
        (json['w'] as num?)?.toDouble() ?? 256.0,
        (json['h'] as num?)?.toDouble() ?? 256.0,
      ),
      priority: (json['priority'] as num?)?.toInt() ?? 0,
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
  final Map<String, dynamic> parameters;

  const ScenarioPluginConfig({
    required this.id,
    this.pluginId,
    required this.displayName,
    this.isEnabled = true,
    required this.kaijuAnchorPoint,
    this.layers = const [],
    this.parameters = const {},
  });

  factory ScenarioPluginConfig.fromJson(Map<String, dynamic> json) {
    final anchorMap = json['kaiju_anchor_point'] as Map?;
    final rawLayers = json['layers'] as List?;

    return ScenarioPluginConfig(
      id: json['id'] as String,
      pluginId: json['plugin_id'] as String?,
      displayName: (json['display_name'] as String?) ?? (json['id'] as String),
      isEnabled: json['is_enabled'] != false,
      kaijuAnchorPoint: Vector2(
        (anchorMap?['x'] as num?)?.toDouble() ?? 128.0,
        (anchorMap?['y'] as num?)?.toDouble() ?? 148.0,
      ),
      layers: rawLayers != null
          ? rawLayers
              .whereType<Map>()
              .map((m) =>
                  ScenarioLayerConfig.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : const [],
      parameters: json['parameters'] is Map
          ? Map<String, dynamic>.from(json['parameters'] as Map)
          : const {},
    );
  }
}
