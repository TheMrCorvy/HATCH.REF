import '../../models/identifiers.dart';
import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'manifest_fields.dart';
import '../scene_element.dart';
import '../city/city_frame.dart' show defaultRebuildMs;

typedef ScenePoint = ({double x, double y});
typedef RoomLightingConfig = ({int sunrise, int sunset});

@immutable
class ScenarioLayerConfig {
  final String spriteAssetOrUrl;
  final ScenePoint _position;
  final ScenePoint _size;
  Vector2 get position => Vector2(_position.x, _position.y);
  Vector2 get size => Vector2(_size.x, _size.y);
  final int priority;

  const ScenarioLayerConfig({
    required this.spriteAssetOrUrl,
    required ScenePoint position,
    required ScenePoint size,
    required this.priority,
  }) : _position = position,
       _size = size;

  factory ScenarioLayerConfig.fromJson(Map<String, Object?> json) {
    return ScenarioLayerConfig(
      spriteAssetOrUrl: json.optional<String>('sprite') ?? '',
      position: (
        x: json.decimal('x', fallback: 0.0),
        y: json.decimal('y', fallback: 0.0),
      ),
      size: (
        x: json.decimal('w', fallback: 256.0),
        y: json.decimal('h', fallback: 256.0),
      ),
      priority: json.integer('priority', fallback: 0),
    );
  }
}

@immutable
class ScenarioPluginConfig {
  final ScenarioKey id;
  final BundleId? pluginId;
  final String displayName;
  final bool isEnabled;
  final ScenePoint _anchor;
  Vector2 get kaijuAnchorPoint => Vector2(_anchor.x, _anchor.y);
  final RoomLightingConfig lighting;
  final int rebuildMs;
  final bool supportsFurniture;
  final List<SceneElement>? elements;
  final List<ScenarioLayerConfig> layers;

  const ScenarioPluginConfig({
    required this.id,
    this.pluginId,
    required this.displayName,
    this.isEnabled = true,
    required ScenePoint kaijuAnchorPoint,
    this.layers = const [],
    this.elements,
    required this.lighting,
    this.rebuildMs = defaultRebuildMs,
    required this.supportsFurniture,
  }) : _anchor = kaijuAnchorPoint;

  factory ScenarioPluginConfig.fromJson(Map<String, Object?> json) {
    final anchorMap = json.fields('kaiju_anchor_point');

    final p = json.fields('parameters');
    final sunrise = p.integer('sunrise_minute', fallback: 360);
    final sunset = p.integer('sunset_minute', fallback: 1080);
    final rebuildMs = p.integer('rebuild_ms', fallback: defaultRebuildMs);
    if (rebuildMs <= 0) {
      throw const FormatException('parameters.rebuild_ms must be positive');
    }
    return ScenarioPluginConfig(
      id: ScenarioKey(json.identifier),
      pluginId: json.bundleId,
      displayName: json.displayName,
      rebuildMs: rebuildMs,
      isEnabled: json.enabled,
      kaijuAnchorPoint: (
        x: anchorMap.decimal('x', fallback: 128.0),
        y: anchorMap.decimal('y', fallback: 148.0),
      ),
      elements:
          p.containsKey('elements')
              ? p.records('elements', SceneElement.fromJson)
              : null,
      layers: json.records('layers', ScenarioLayerConfig.fromJson),
      lighting:
          sunrise >= 0 && sunset < 1440 && sunrise < sunset
              ? (sunrise: sunrise, sunset: sunset)
              : (sunrise: 360, sunset: 1080),
      supportsFurniture: p.optional<bool>('supports_furniture') ?? false,
    );
  }
}
