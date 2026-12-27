import '../scene_art.dart';
import 'room_tones.dart';

void drawDesk(SceneArt art) {
  art.bevel(4, 6, 84, 58, 3, art.shadow);
  art.bevel(0, 0, 84, 58, 3, ink);
  art.bevel(3, 3, 78, 49, 2, white);
  art.block(5, 52, 74, 3, silver);
  for (final x in [4.0, 72.0]) {
    art.block(x, 57, 8, 5, ink);
  }

  // Monitor seen over its top edge, support neck and stand.
  art.bevel(27, 16, 26, 10, 2, ink);
  art.block(30, 22, 20, 2, silver);
  art.block(35, 9, 10, 12, ink);
  art.block(38, 12, 4, 7, steel);
  art.bevel(16, 6, 48, 11, 2, ink);
  art.block(19, 8, 42, 2, silver);
  art.block(19, 12, 42, 2, art.cloth);
  art.block(56, 12, 3, 2, white);

  // Separate keys, space bar and mouse with a wheel.
  art.bevel(17, 30, 44, 18, 2, ink);
  for (double y = 32; y < 44; y += 4) {
    for (double x = 20; x < 59; x += 5) {
      art.block(x, y, 3, 2, white);
    }
  }
  art.block(28, 44, 21, 2, white);
  art.bevel(65, 31, 11, 16, 3, ink);
  art.bevel(67, 33, 7, 11, 2, art.cloth);
  art.block(69, 33, 3, 5, ink);

  // Handle and dark coffee inside a bright ceramic rim.
  art.block(8, 25, 5, 6, ink);
  art.bevel(5, 15, 12, 12, 3, ink);
  art.bevel(7, 17, 8, 8, 2, white);
  art.block(9, 19, 4, 4, steel);
}
