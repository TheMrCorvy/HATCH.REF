import 'dart:ui';
import '../../plugins/scene_art.dart';
import '../../plugins/scene_element.dart';
import 'room_lighting.dart';

class CelestialSkyResources {
  static const elements = <SceneElement>[
    SceneElement(ScenePlugin.sky),
    SceneElement(ScenePlugin.stars),
    SceneElement(ScenePlugin.streaks),
    SceneElement(ScenePlugin.disc),
    SceneElement(ScenePlugin.clouds),
    SceneElement(ScenePlugin.birds),
  ];
  void render(Canvas canvas, RoomLighting light, {double visibleHeight = 256}) {
    SceneElement.render(
      SceneArt(canvas, light, visibleHeight: visibleHeight),
      elements,
    );
  }
}
