import 'dart:ui';
import '../scene_art.dart';
import '../scene_element.dart';
import '../../core/sprite_engine/room_lighting.dart';

class MainRoomSceneRenderer {
  static const elements = <SceneElement>[
    SceneElement(ScenePlugin.floor),
    SceneElement(ScenePlugin.cristal, 48, 64),
    SceneElement(ScenePlugin.bed, 98, 29),
    SceneElement(ScenePlugin.desk, 17, 123),
    SceneElement(ScenePlugin.chair, 57, 210),
  ];
  static void render(
    Canvas canvas,
    RoomLighting light, {
    List<SceneElement>? parts,
    double doorOpen = 0,
  }) {
    SceneElement.render(
      SceneArt(canvas, light, doorOpen: doorOpen.clamp(0, 1)),
      parts ?? elements,
    );
  }
}
