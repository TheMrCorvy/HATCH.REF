import 'package:flutter/material.dart';
import '../../core/sprite_engine/celestial_sky_resources.dart';
import '../../core/sprite_engine/room_lighting.dart';

/// Draws the home as a small top-down floor plan on the shared 256px stage.
class MainRoomSceneRenderer {
  const MainRoomSceneRenderer._();

  static void render(
    Canvas canvas,
    RoomLighting lighting, {
    double doorOpen = 0,
  }) {
    final floor = _paint(lighting.tone(184, 66));
    final alternateFloor = _paint(lighting.tone(198, 78));
    final wall = _paint(lighting.tone(94, 34));
    final dark = _paint(const Color(0xff181818));
    final light = _paint(const Color(0xffeeeeee));
    final glow = _paint(lighting.isDay ? const Color(0xffdedede) : dark.color);
    void block(double x, double y, double w, double h, Paint paint) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);

    // Overhead floor tiles and a continuous boundary wall.
    block(0, 0, 256, 256, floor);
    for (int y = 16; y < 248; y += 32) {
      for (int x = 16; x < 248; x += 32) {
        if ((x ~/ 32 + y ~/ 32).isEven) {
          block(x.toDouble(), y.toDouble(), 30, 30, alternateFloor);
        }
      }
    }
    block(0, 0, 256, 8, dark);
    block(0, 8, 8, 240, dark);
    block(248, 8, 8, 240, dark);
    block(0, 248, 256, 8, dark);

    // Large trapezoid window reuses the exact city sky resource through a clip.
    final window =
        Path()
          ..moveTo(54, 4)
          ..lineTo(202, 4)
          ..lineTo(226, 78)
          ..lineTo(30, 78)
          ..close();
    canvas.save();
    canvas.clipPath(window);
    canvas.translate(30, 4);
    canvas.scale(196 / 256, 74 / 256);
    CelestialSkyResources().render(canvas, lighting);
    canvas.restore();
    canvas.drawPath(
      window,
      Paint()
        ..color = dark.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..isAntiAlias = false,
    );

    // Desk occupies a 128px footprint; screen, keyboard and chair are top surfaces.
    block(16, 88, 128, 56, dark);
    block(21, 93, 118, 46, floor);
    block(41, 98, 78, 24, dark);
    block(46, 102, 68, 16, glow);
    block(40, 127, 80, 9, dark);
    block(60, 129, 40, 4, light);

    // Bed is kaiju-width. The pillow and blanket remain visible around its curl.
    block(64, 150, 128, 60, dark);
    block(70, 156, 116, 48, light);
    block(76, 162, 104, 36, alternateFloor);
    block(81, 168, 21, 26, light);
    block(108, 166, 72, 32, floor);

    // Bottom-left door opens into the room, matching the kaiju's facing.
    block(8, 172, 44, 76, dark);
    final panelWidth = 34 * (1 - doorOpen.clamp(0, 1) * 0.82);
    block(12, 178, panelWidth, 64, wall);
    block(40, 206, 5, 5, light);
  }

  static Paint _paint(Color color) =>
      Paint()
        ..color = color
        ..isAntiAlias = false;
}
