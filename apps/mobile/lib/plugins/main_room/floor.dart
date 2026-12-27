import 'dart:math' as math;
import '../scene_art.dart';
import 'room_tones.dart';
import 'main_room_layout.dart';

void drawFloor(SceneArt art) {
  final doorOpen = art.doorOpen;
  art.block(0, 0, 256, 256, ink);
  art.block(6, 6, 244, 244, steel);
  const sill = MainRoomLayout.threshold;
  art.block(8, 8, 240, sill - 8, art.floor);
  for (var row = 0; row < 10; row++) {
    final y = 8.0 + 24 * row;
    art.block(8, y, 240, 2, art.seam);
    for (double x = 26.0 + (row * 37 % 84); x < 240; x += 92) {
      art.block(x, y, 2, 24, art.seam);
      art.block(x - 14, y + 5, 10, 1, art.seam);
      art.block(x + 4, y + 17, 5, 1, art.seam);
    }
  }
  art.block(8, 8, 240, 5, art.shadow);
  art.block(8, 13, 4, 235, art.shadow);
  art.block(12, sill - 3, 236, 3, art.seam);

  if (doorOpen > 0) _door(art, doorOpen);
}

void _door(SceneArt art, double fraction) {
  const width = MainRoomLayout.opening;
  const hinge = MainRoomLayout.hinge;
  const sill = MainRoomLayout.threshold;
  final left = hinge.dx - width;
  art.block(left, sill - 3, width, 11, art.floor);
  art.block(left, sill + 4, width, 4, art.seam);
  for (final edge in [left - 8, hinge.dx]) {
    art.block(edge, sill - 5, 8, 13, ink);
    art.block(edge + 2, sill - 3, 4, 9, white);
    art.block(edge + 2, sill + 1, 4, 3, steel);
  }

  // The whole leaf, including the latch, pivots around the right jamb.
  art.canvas.save();
  art.canvas.translate(hinge.dx, hinge.dy);
  final eased = fraction * fraction * (3 - 2 * fraction);
  art.canvas.rotate(eased * math.pi / 2);
  art.block(-width, -8, width, 8, ink);
  art.block(-width + 2, -6, width - 4, 4, silver);
  art.block(-width + 3, -6, width - 6, 2, white);
  art.block(-width + 6, -11, 6, 7, ink);
  art.block(-width + 7, -10, 4, 3, white);
  art.canvas.restore();
}
