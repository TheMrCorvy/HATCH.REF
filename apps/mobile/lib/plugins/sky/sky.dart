import '../scene_art.dart';

void drawSky(SceneArt art) {
  art.block(0, 0, 256, 256, art.light.sky);
}
