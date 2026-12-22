import 'dart:async';
import '../models/manifest_fields.dart';
import 'package:flame/components.dart';
import '../../core/sprite_engine/procedural_pixel_renderer.dart';
import '../models/customization_plugin_config.dart';
import '../models/scenario_plugin_config.dart';

class GenericScenarioBuilder {
  static void _attach(FutureOr<void> addition) {
    if (addition is Future<void>) unawaited(addition);
  }

  /// Builds a complete 1-bit dithered Flame scene graph from data configuration.
  /// Automatically falls back to [ProceduralScenarioLayerComponent] if a PNG asset
  /// is not yet present on disk.
  static Component buildScene({
    required ScenarioPluginConfig scenarioConfig,
    required PositionComponent kaijuComponent,
    required List<CustomizationPluginConfig> placedFurniture,
    required Sprite? Function(String assetOrUrl) spriteLoader,
  }) {
    final sceneRoot = PositionComponent(position: Vector2.zero());

    for (final layer in scenarioConfig.layers) {
      final sprite = spriteLoader(layer.spriteAssetOrUrl);
      if (sprite != null) {
        _attach(
          sceneRoot.add(
            SpriteComponent(
              sprite: sprite,
              position: layer.position,
              size: layer.size,
              priority: layer.priority,
            ),
          ),
        );
      } else {
        _attach(
          sceneRoot.add(
            ProceduralScenarioLayerComponent(
              layerKey: layer.spriteAssetOrUrl,
              position: layer.position,
              size: layer.size,
              priority: layer.priority,
            ),
          ),
        );
      }
    }

    if (scenarioConfig.supportsFurniture) {
      for (final item in placedFurniture) {
        final spriteUrl = item.renderData.optional<String>('sprite_url');
        if (spriteUrl == null) continue;
        final sprite = spriteLoader(spriteUrl);
        if (sprite == null) continue;
        final x = item.renderData.decimal('x', fallback: 0.0);
        final y = item.renderData.decimal('y', fallback: 0.0);
        final w = item.renderData.decimal('width', fallback: 32.0);
        final h = item.renderData.decimal('height', fallback: 32.0);
        final z = item.renderData.integer('priority', fallback: 30);

        _attach(
          sceneRoot.add(
            SpriteComponent(
              sprite: sprite,
              position: Vector2(x, y),
              size: Vector2(w, h),
              priority: z.clamp(21, 49),
            ),
          ),
        );
      }
    }

    kaijuComponent.position = scenarioConfig.kaijuAnchorPoint;
    kaijuComponent.priority = 50;
    _attach(sceneRoot.add(kaijuComponent));

    return sceneRoot;
  }
}
