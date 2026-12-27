import '../scene_art.dart';
import 'sky_tones.dart';

void drawStars(SceneArt art) {
  if (art.light.isDay) return;
  for (int i = 0; i < 32; i++) {
    final x = (13 + i * 73 % 235).toDouble();
    final y = (9 + i * 41 % 108).toDouble();
    art.block(x, y, 2, 2, white);
    if (i % 7 == 0) {
      art.block(x - 2, y, 6, 2, white);
      art.block(x, y - 2, 2, 6, white);
    }
  }
}
