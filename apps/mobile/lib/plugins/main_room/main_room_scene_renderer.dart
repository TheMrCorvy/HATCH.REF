import 'dart:math' as math;
import 'dart:ui';

import '../../core/sprite_engine/room_lighting.dart';
import 'main_room_layout.dart';

part 'room_furniture.dart';
part 'room_workstation.dart';

/// Overhead view in grayscale. The viewport applies the active two-tone palette.
class MainRoomSceneRenderer {
  const MainRoomSceneRenderer._();

  static void render(
    Canvas canvas,
    RoomLighting lighting, {
    double doorOpen = 0,
  }) {
    _RoomArt(canvas, lighting)
      ..floorPlan(doorOpen.clamp(0, 1))
      ..cristal()
      ..bed()
      ..desk()
      ..chair();
  }
}

const _ink = Color(0xff000000);
const _white = Color(0xffffffff);
const _steel = Color(0xff646464);
const _silver = Color(0xffadadad);

class _RoomArt {
  _RoomArt(this.canvas, RoomLighting light)
    : floor = light.tone(229, 238),
      seam = light.tone(168, 177),
      shadow = light.tone(98, 116),
      cloth = light.tone(168, 196);

  final Canvas canvas;
  final Color floor, seam, shadow, cloth;
  final _paint = Paint()..isAntiAlias = false;

  void block(double x, double y, double w, double h, Color tone) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), _paint..color = tone);
  }

  // Clipped corners stay chunky even at the smallest viewport size.
  void bevel(double x, double y, double w, double h, double cut, Color tone) {
    block(x + cut, y, w - cut * 2, h, tone);
    block(x, y + cut, w, h - cut * 2, tone);
  }

  void floorPlan(double doorOpen) {
    block(0, 0, 256, 256, _ink);
    block(6, 6, 244, 244, _steel);
    const sill = MainRoomLayout.threshold;
    block(8, 8, 240, sill - 8, floor);
    for (var row = 0; row < 10; row++) {
      final y = 8.0 + 24 * row;
      block(8, y, 240, 2, seam);
      for (double x = 26.0 + (row * 37 % 84); x < 240; x += 92) {
        block(x, y, 2, 24, seam);
        block(x - 14, y + 5, 10, 1, seam);
        block(x + 4, y + 17, 5, 1, seam);
      }
    }
    block(8, 8, 240, 5, shadow);
    block(8, 13, 4, 235, shadow);
    block(12, sill - 3, 236, 3, seam);

    if (doorOpen > 0) _door(doorOpen);
  }

  void _door(double fraction) {
    const width = MainRoomLayout.opening;
    const hinge = MainRoomLayout.hinge;
    const sill = MainRoomLayout.threshold;
    final left = hinge.dx - width;
    block(left, sill - 3, width, 11, floor);
    block(left, sill + 4, width, 4, seam);
    for (final edge in [left - 8, hinge.dx]) {
      block(edge, sill - 5, 8, 13, _ink);
      block(edge + 2, sill - 3, 4, 9, _white);
      block(edge + 2, sill + 1, 4, 3, _steel);
    }

    // The whole leaf, including the latch, pivots around the right jamb.
    canvas.save();
    canvas.translate(hinge.dx, hinge.dy);
    final eased = fraction * fraction * (3 - 2 * fraction);
    canvas.rotate(eased * math.pi / 2);
    block(-width, -8, width, 8, _ink);
    block(-width + 2, -6, width - 4, 4, _silver);
    block(-width + 3, -6, width - 6, 2, _white);
    block(-width + 6, -11, 6, 7, _ink);
    block(-width + 7, -10, 4, 3, _white);
    canvas.restore();
  }
}
