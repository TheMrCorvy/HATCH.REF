import 'models/manifest_fields.dart';
import 'scene_art.dart';
import 'main_room/floor.dart';
import 'main_room/cristal.dart';
import 'main_room/bed.dart';
import 'main_room/desk.dart';
import 'main_room/chair.dart';
import 'sky/sky.dart';
import 'sky/stars.dart';
import 'sky/streaks.dart';
import 'sky/disc.dart';
import 'sky/clouds.dart';
import 'sky/birds.dart';
import 'city/skyline.dart';
import 'city/towers.dart';
import 'city/shops.dart';
import 'city/road.dart';
import 'city/construction.dart';
import 'city/plant.dart';

/// The manifest can only select compiled, stateless drawing plugins.
enum ScenePlugin {
  floor(drawFloor),
  cristal(drawCristal),
  bed(drawBed),
  desk(drawDesk),
  chair(drawChair),
  sky(drawSky),
  stars(drawStars),
  streaks(drawStreaks),
  disc(drawDisc),
  clouds(drawClouds),
  birds(drawBirds),
  skyline(drawSkyline),
  towers(drawTowers),
  shops(drawShops),
  construction(drawConstruction),
  plant(drawPlant),
  road(drawRoad);

  const ScenePlugin(this.draw);
  final void Function(SceneArt) draw;
}

class SceneElement {
  const SceneElement(this.plugin, [this.x = 0, this.y = 0]);
  final ScenePlugin plugin;
  final double x, y;

  factory SceneElement.fromJson(Map<String, Object?> json) {
    final key = json.requiredText('plugin');
    final plugin = ScenePlugin.values.asNameMap()[key];
    if (plugin == null) {
      throw FormatException('plugin unknown scene element $key');
    }
    return SceneElement(
      plugin,
      json.decimal('x', fallback: 0),
      json.decimal('y', fallback: 0),
    );
  }

  static void render(SceneArt art, List<SceneElement> elements) {
    for (final element in elements) {
      art.canvas.save();
      try {
        art.canvas.translate(element.x, element.y);
        element.plugin.draw(art);
      } finally {
        art.canvas.restore();
      }
    }
  }
}
