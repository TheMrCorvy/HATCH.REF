import '../scene_art.dart';
import 'room_tones.dart';

void drawChair(SceneArt art) {
  art.bevel(-22, -15, 52, 48, 8, art.shadow);
  for (final side in [-1.0, 1.0]) {
    // Casters extend past the seat in all four corners.
    for (final y in [-23.0, 17.0]) {
      art.block(20 * side - 4, y, 8, 7, ink);
      art.block(20 * side - 2, y + 2, 4, 2, silver);
    }
  }
  art.bevel(-19, -22, 38, 43, 5, ink);
  art.bevel(-16, -19, 32, 34, 4, silver);
  art.bevel(-14, -17, 28, 26, 4, art.cloth);
  art.block(-10, -16, 20, 2, white);
  for (final x in [-27.0, 18.0]) {
    art.bevel(x, -13, 9, 26, 2, ink);
    art.block(x + 3, -10, 3, 18, silver);
  }
  // Curved padded back wraps toward the armrests.
  art.bevel(-23, 11, 46, 14, 3, ink);
  art.block(-16, 21, 32, 7, ink);
  art.block(-19, 14, 38, 4, silver);
  art.block(-14, 18, 28, 3, white);
}
