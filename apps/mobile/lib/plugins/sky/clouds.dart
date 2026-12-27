import '../scene_art.dart';
import 'sky_tones.dart';

void drawClouds(SceneArt art) {
  if (!art.light.isDay) return;
  for (final (x, y) in const <(double, double)>[
    (16, 57),
    (120, 68),
    (198, 38),
  ]) {
    art.block(x, y, 46, 2, art.light.tone(92, 206));
    art.block(x + 9, y - 3, 26, 3, art.light.tone(92, 206));
    art.block(x + 15, y - 6, 10, 3, art.light.tone(92, 206));
    art.block(x + 20, y + 4, 32, 1, art.disc);
  }
}
