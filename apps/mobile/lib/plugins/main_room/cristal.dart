import '../scene_art.dart';
import 'room_tones.dart';

void drawCristal(SceneArt art) {
  art.bevel(-16, -14, 40, 40, 8, art.shadow);
  art.bevel(-20, -20, 40, 40, 8, ink);
  art.bevel(-17, -17, 34, 34, 7, white);
  art.bevel(-13, -13, 26, 26, 5, steel);
  // Stagger the cristal points so the base shows between them.
  for (final (dx, dy, count) in const [
    (-3.0, -2.0, 8),
    (2.0, -3.0, 9),
    (3.0, 1.0, 8),
    (1.0, 3.0, 6),
    (-3.0, 2.0, 7),
    (-1.0, -3.0, 5),
  ]) {
    for (var i = 1; i <= count; i++) {
      final r =
          i == count
              ? 3.0
              : i == count - 1
              ? 5.0
              : 7.0;
      art.block(i * dx - r, i * dy - r, r * 2, r * 2, ink);
    }
    for (var i = 2; i < count; i++) {
      art.block(i * dx - 2, i * dy - 2, 5, 5, silver);
      art.block(i * dx - 2, i * dy - 2, 2, 2, white);
    }
  }
}
