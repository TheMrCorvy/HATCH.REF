import '../scene_art.dart';
import 'room_tones.dart';
import 'main_room_layout.dart';

void drawBed(SceneArt art) {
  const pad = MainRoomLayout.mattress;
  final w = pad.width, h = pad.height;

  // Raised rails with a thick headboard and two square end posts.
  art.bevel(-6, 0, w + 16, h + 12, 4, art.shadow);
  art.bevel(-9, -6, w + 15, h + 12, 3, ink);
  art.block(-6, 0, 3, h, silver);
  for (final y in [-9.0, h - 1]) {
    art.block(-11, y, 11, 10, ink);
    art.block(-8, y + 2, 5, 5, white);
  }
  art.bevel(0, 0, w, h, 3, white);
  art.block(3, h - 4, w - 6, 4, art.cloth);

  // Pillow with a pinched seam and a small contact shadow.
  art.bevel(8, 12, 47, 58, 4, silver);
  art.bevel(5, 8, 47, 58, 3, ink);
  art.bevel(7, 10, 43, 54, 3, white);
  art.block(9, 16, 3, 6, art.cloth);
  art.block(45, 52, 3, 6, art.cloth);
  art.block(11, 60, 34, 4, art.cloth);

  // Folded sheet and a stitched stripe at the foot of the quilt.
  art.block(56, 0, w - 59, h, art.cloth);
  art.block(56, 0, 3, h, ink);
  art.block(59, 0, 10, h, white);
  art.block(69, 0, 2, h, steel);
  art.block(w - 21, 0, 3, h, white);
  art.block(w - 15, 0, 6, h, steel);
  art.block(w - 9, 0, 2, h, white);
  art.block(59, h - 5, w - 62, 5, silver);
  for (double x = 75; x < w - 21; x += 8) {
    art.block(x, 5, 4, 2, white);
    art.block(x, h - 9, 4, 2, white);
  }
}
