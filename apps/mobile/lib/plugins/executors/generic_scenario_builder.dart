import 'package:flame/components.dart';
import '../../core/sprite_engine/procedural_pixel_renderer.dart';
import '../models/customization_plugin_config.dart';
import '../models/scenario_plugin_config.dart';

class GenericScenarioBuilder {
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
        sceneRoot.add(
          SpriteComponent(
            sprite: sprite,
            position: layer.position,
            size: layer.size,
            priority: layer.priority,
          ),
        );
      } else {
        sceneRoot.add(
          ProceduralScenarioLayerComponent(
            layerKey: layer.spriteAssetOrUrl,
            position: layer.position,
            size: layer.size,
            priority: layer.priority,
          ),
        );
      }
    }

    if (scenarioConfig.parameters['supports_furniture'] == true) {
      for (final item in placedFurniture) {
        final spriteUrl = item.renderData['sprite_url'] as String?;
        if (spriteUrl == null) continue;
        final sprite = spriteLoader(spriteUrl);
        if (sprite == null) continue;
        final x = (item.renderData['x'] as num?)?.toDouble() ?? 0.0;
        final y = (item.renderData['y'] as num?)?.toDouble() ?? 0.0;
        final w = (item.renderData['width'] as num?)?.toDouble() ?? 32.0;
        final h = (item.renderData['height'] as num?)?.toDouble() ?? 32.0;
        final z = (item.renderData['priority'] as num?)?.toInt() ?? 30;

        sceneRoot.add(
          SpriteComponent(
            sprite: sprite,
            position: Vector2(x, y),
            size: Vector2(w, h),
            priority: z.clamp(21, 49),
          ),
        );
      }
    }

    kaijuComponent.position = scenarioConfig.kaijuAnchorPoint;
    kaijuComponent.priority = 50;
    sceneRoot.add(kaijuComponent);

    return sceneRoot;
  }
}
