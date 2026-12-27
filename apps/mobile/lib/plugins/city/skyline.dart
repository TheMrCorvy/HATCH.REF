import '../scene_art.dart';
import 'city_tones.dart';

void drawSkyline(SceneArt art) {
  art.canvas.translate(art.city.pan, 0);
  for (int i = 0; i < 18; i++) {
    final height = 28.0 + (i * 37) % 58;
    final x = 15.0 * i;
    art.facade(x, height + 4, () {
      art.block(x, base - height, 14, height, art.mist);
      art.block(x + 3, base - height - 4, 8, 4, art.mist);
    });
  }
}
