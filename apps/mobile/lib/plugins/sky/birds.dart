import '../scene_art.dart';
import 'sky_tones.dart';

void drawBirds(SceneArt art) {
  if (!art.light.isDay) return;
  for (final (x, y) in const <(double, double)>[(74, 82), (89, 76), (97, 88)]) {
    art.block(x, y, 4, 1, art.disc);
    art.block(x + 4, y + 1, 2, 2, art.disc);
    art.block(x + 6, y, 4, 1, art.disc);
  }
}
