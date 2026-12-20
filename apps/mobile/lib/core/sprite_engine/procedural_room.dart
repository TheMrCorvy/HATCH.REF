import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../plugins/city/city_scene_renderer.dart';
import '../../plugins/main_room/main_room_scene_renderer.dart';
import 'room_lighting.dart';

const roomFloor = 224.0;
Vector2 roomAnchor() => Vector2(128, roomFloor - 44);

/// Generic Flame layer that delegates environment visuals to the active plugin.
class ProceduralScenarioLayerComponent extends PositionComponent {
  String layerKey;
  double doorOpen = 0;
  RoomLighting lighting = const RoomLighting.noon();

  ProceduralScenarioLayerComponent({
    required this.layerKey,
    required super.position,
    required super.size,
    required super.priority,
  });

  @override
  void render(Canvas canvas) {
    switch (layerKey) {
      case 'city':
        CitySceneRenderer.render(canvas, lighting);
      case 'main_room':
      case 'default_room':
        MainRoomSceneRenderer.render(canvas, lighting, doorOpen: doorOpen);
    }
  }
}
