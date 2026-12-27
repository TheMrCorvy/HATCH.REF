import '../scene_art.dart';
import 'sky_tones.dart';

void drawStreaks(SceneArt art) {
  if (art.light.isDay) return;
  // Two short diagonal streaks read as shooting stars and drift by night phase.
  final drift = art.light.progress * 36;
  for (final (x, y) in const <(double, double)>[(28, 52), (146, 30)]) {
    final start = (x + drift) % 238;
    art.block(start, y, 13, 2, white);
    art.block(start + 9, y + 2, 5, 2, white);
    art.block(start + 12, y + 4, 2, 2, white);
  }
}
