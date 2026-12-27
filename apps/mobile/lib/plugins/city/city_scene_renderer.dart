import 'dart:ui';
import '../scene_art.dart';
import '../scene_element.dart';
import 'city_frame.dart';
import '../../core/sprite_engine/room_lighting.dart';
import '../../core/sprite_engine/celestial_sky_resources.dart';

class CitySceneRenderer {
  static const elements = <SceneElement>[
    ...CelestialSkyResources.elements,
    SceneElement(ScenePlugin.skyline),
    SceneElement(ScenePlugin.towers),
    SceneElement(ScenePlugin.shops),
    SceneElement(ScenePlugin.construction),
    SceneElement(ScenePlugin.plant),
    SceneElement(ScenePlugin.road),
  ];
  static void render(
    Canvas canvas,
    RoomLighting light, {
    List<SceneElement>? parts,
    CityFrame frame = const CityFrame(),
  }) {
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(0, 0, 256, 256), doAntiAlias: false);
    SceneElement.render(
      SceneArt(canvas, light, city: frame),
      parts ?? elements,
    );
    canvas.restore();
  }
}
