import '../scene_art.dart';
import 'city_tones.dart';

void drawShops(SceneArt art) {
  art.canvas.translate(art.city.pan, 0);
  for (int i = 0; i < 10; i++) {
    final x = 26.0 * i;
    final h = 12.0 + (i * 11) % 24;
    art.facade(x, h, () {
      art.block(x, base - h, 25, h, ink);
      art.block(x + 1, base - h + 2, 23, h - 2, art.mist);
      art.block(x + 4, base - h + 5, 16, 4, art.shade);
      art.block(x + 9, base - 7, 6, 7, ink);
    });
  }
}
