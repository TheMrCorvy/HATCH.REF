# Plugins: 04 Scenarios and Environments

This document specifies the data-driven architecture, generic Flame scene builder, and composability rules for **Scenario Plugins** in the **Unix Tamagotchi**.

---

## 1. Architectural Concept: Data-Driven Decoupled Scenarios

**Current Android PoC.** The app has two active scenarios: `main_room` (public plugin scenario 1) and `city` (scenario 2). `PluginEngine` reads their backend-shaped records through the fake API handler. The Flame layer delegates rendering to `plugins/main_room/MainRoomSceneRenderer` or `plugins/city/CitySceneRenderer`. The windowless room draws its bed, desk, chair and hinged bottom entrance from overhead. Both scenarios draw the same sky with `CelestialSkyResources`. The city shows it behind the skyline and the room shows it above the top wall when the viewport has extra height. The scenes share the 256 × 256 stage and kaiju renderer. See the [room layout and travel rules](../Design/03-kaiju-dithered-sprite-engine.md#overhead-room-and-travel) for their distinct anchors and paths. The room scene provider reads configured sunrise and sunset minutes, defaulting to 360 and 1080 for invalid or missing pairs. Existing saved `default_room` keys migrate to `main_room` while numeric public scenario IDs remain at the engine boundary.

**Phase 2.** Connect the selected `ScenarioPluginConfig` to `GenericScenarioBuilder` with the remote manifest rollout. Pass the configured layers, anchor point and placed furniture to the active Flame scene. Keep the procedural renderer for missing assets. Verify a manifest change moves the anchor without a client rebuild and that disabling the target scenario removes dependent actions.

Scenarios are **completely decoupled from actions**:

- An action (e.g., "City Rampage" or "Crush Tanks") specifies which `target_scenario_id` to load (e.g., `"metropolis_ruins"` or `"hospital_bed"`).
- Crucially, the product team can **create brand-new scenarios or rebind actions to different scenarios dynamically** via backend JSON parameters. For example, if a seasonal event features city destruction in a futuristic skyline or containment inside an arctic silo, the backend defines the new scenario's sprite layers and overrides the action's `target_scenario_id` without modifying a single line of Flutter code.

```mermaid
flowchart TD
    Action["Action: 'city_destruction'"]
    BackendOverride{"Backend specifies\ntarget_scenario_id"}

    Action --> BackendOverride
    BackendOverride -->|"target_scenario_id: 'metropolis_ruins'"| Ruins["Metropolis Ruins Scenario\n(Skyscrapers, dithered smoke, rubble sprites\nmatching Desing References/Godzila.webp)"]
    BackendOverride -->|"target_scenario_id: 'hospital_bed'"| Hospital["Hospital Bed Scenario\n(Containment clinic, vital monitor, bed sprites)"]
    BackendOverride -->|"target_scenario_id: 'default_room'"| Room["Default Terminal Habitat Room\n(Kaiju room with furniture slots)"]
```

---

Scenario availability follows the release plan. The PoC renders `main_room` and `city`. Eat and Play are associated with `city`; Sleep is associated with `main_room`. Public action metadata keeps all three buttons visible in both contexts. When changing scenarios, the kaiju leaves through the bottom wall of the room or the left edge of the city. The screen fades to black for the swap and fades back in at the destination. Exit duration is configurable with a 2,000 ms minimum; PoC exit, scene fade and door durations are 2,200 ms, 800 ms and 1,200 ms. For Sleep the kaiju walks in from below and the door closes behind it before the sleep sequence starts. Eat and Play remain in the city after their action completes. Phase 2 events may add scenarios such as `metropolis_ruins`; work and the `hospital_bed` clinic scenario arrive in Phase 3.

## 2. Unified 1-Bit Dithered Scene Rendering

Every scenario configuration generates a scene for the Flame engine viewport via `GenericScenarioBuilder`. The rendering pipeline operates in two stages:

1. **Low-Resolution Compositing**: `GenericScenarioBuilder` constructs a scene graph of `SpriteComponent` and `PositionComponent` objects from the scenario's JSON `layers` array (background, environment props, placed group furniture, the Kaiju + any equipped clothing layers, and foreground effects) at a low virtual resolution (e.g., 256×256). When layer PNG assets are not yet present in `assets/sprites/` during the PoC, `GenericScenarioBuilder` falls back to procedural pixel-art layer components (`ProceduralScenarioLayerComponent`) drawn directly on the Flame `Canvas`.
2. **Post-Processing Pipeline**: A global Fragment Shader is applied to the viewport, processing the scene using an ordered Bayer matrix to achieve the signature 1-bit dithered shading. The final output is upscaled using nearest-neighbor filtering to provide crisp, chunky pixels underneath the Flutter native-resolution UI layer.

---

## 3. Generic Scenario Builder (`lib/plugins/executors/generic_scenario_builder.dart`)

Instead of writing separate Dart classes for `HospitalBedScenarioPlugin` or `MetropolisRuinsScenarioPlugin`, `GenericScenarioBuilder` reads any `ScenarioPluginConfig` JSON payload and assembles the Flame component tree dynamically:

```dart
import 'package:flame/components.dart';
import '../models/scenario_plugin_config.dart';
import '../models/customization_plugin_config.dart';

class GenericScenarioBuilder {
  /// Builds a complete 1-bit dithered Flame scene graph from data configuration.
  /// If [spriteLoader] returns null (e.g. PNG asset not yet bundled in PoC),
  /// falls back to [proceduralLayerBuilder] so the scene still renders pixel-art layers.
  static Component buildScene({
    required ScenarioPluginConfig scenarioConfig,
    required Component kaijuComponent,
    required List<CustomizationPluginConfig> placedFurniture,
    required Sprite? Function(String assetOrUrl) spriteLoader,
    PositionComponent Function(ScenarioLayerConfig layer)? proceduralLayerBuilder,
  }) {
    final sceneRoot = PositionComponent(position: Vector2.zero());

    // 1. Add all scenario layers (backgrounds at priority 0-20, props at 21-49, foreground at 51-100)
    for (final layer in scenarioConfig.layers) {
      final sprite = spriteLoader(layer.spriteAssetOrUrl);
      if (sprite != null) {
        sceneRoot.add(SpriteComponent(
          sprite: sprite,
          position: layer.position,
          size: layer.size,
          priority: layer.priority,
        ));
      } else if (proceduralLayerBuilder != null) {
        sceneRoot.add(proceduralLayerBuilder(layer));
      }
    }

    // 2. If this scenario supports room furniture (e.g. 'default_room'), render placed furniture (priority 21-49)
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

        sceneRoot.add(SpriteComponent(
          sprite: sprite,
          position: Vector2(x, y),
          size: Vector2(w, h),
          priority: z.clamp(21, 49),
        ));
      }
    }

    // 3. Anchor the Kaiju sprite at the scenario's configured kaijuAnchorPoint (priority 50)
    if (kaijuComponent is PositionComponent) {
      kaijuComponent.position = scenarioConfig.kaijuAnchorPoint;
    }
    kaijuComponent.priority = 50;
    sceneRoot.add(kaijuComponent);

    return sceneRoot;
  }
}
```

---

## 4. Example Data Configurations: `hospital_bed` & `metropolis_ruins`

```json
[
    {
        "id": "hospital_bed",
        "plugin_id": "clinic_recovery_pack",
        "display_name": "Clinic Recovery Ward",
        "is_enabled": true,
        "kaiju_anchor_point": { "x": 128, "y": 160 },
        "parameters": {
            "supports_furniture": false,
            "vital_monitor": true,
            "iv_drip_level": "FULL"
        },
        "layers": [
            {
                "sprite": "scenarios/clinic_wall.png",
                "x": 0,
                "y": 0,
                "w": 256,
                "h": 256,
                "priority": 0
            },
            {
                "sprite": "scenarios/vital_monitor.png",
                "x": 20,
                "y": 100,
                "w": 32,
                "h": 32,
                "priority": 5
            },
            {
                "sprite": "scenarios/bed.png",
                "x": 64,
                "y": 140,
                "w": 128,
                "h": 64,
                "priority": 10
            },
            {
                "sprite": "scenarios/iv_drip_full.png",
                "x": 160,
                "y": 120,
                "w": 16,
                "h": 64,
                "priority": 60
            }
        ]
    },
    {
        "id": "metropolis_ruins",
        "plugin_id": "city_rampage_pack",
        "display_name": "Metropolis Ruins Destruction Zone",
        "is_enabled": true,
        "kaiju_anchor_point": { "x": 128, "y": 160 },
        "parameters": {
            "supports_furniture": false,
            "skyline_theme": "TOKYO_1954"
        },
        "layers": [
            {
                "sprite": "scenarios/metropolis_skyline.png",
                "x": 0,
                "y": 0,
                "w": 256,
                "h": 256,
                "priority": 0
            },
            {
                "sprite": "scenarios/crumbling_skyscraper.png",
                "x": 30,
                "y": 80,
                "w": 80,
                "h": 160,
                "priority": 15
            },
            {
                "sprite": "scenarios/rubble_smoke_foreground.png",
                "x": 0,
                "y": 180,
                "w": 256,
                "h": 76,
                "priority": 65
            }
        ]
    }
]
```
