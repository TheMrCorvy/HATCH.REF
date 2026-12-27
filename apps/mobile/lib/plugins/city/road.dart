import '../scene_art.dart';
import 'city_tones.dart';

void drawRoad(SceneArt art) {
  art.block(0, base, 256, 32, art.mist);
  art.block(0, base, 256, 3, ink);
  art.block(0, base + 14, 256, 18, art.shade);
  for (double x = art.city.pan % 26 - 26; x < 256; x += 26) {
    art.block(x, base + 21, 14, 2, sky);
  }
}
