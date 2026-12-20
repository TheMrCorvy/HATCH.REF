import 'package:flutter/material.dart';
import '../../core/sprite_engine/room_lighting.dart';
import '../../core/sprite_engine/celestial_sky_resources.dart';

class CitySceneRenderer {
  const CitySceneRenderer._();

  static void render(Canvas canvas, RoomLighting lighting) {
    final ink = _paint(const Color(0xff151515));
    final shade = _paint(lighting.tone(84, 120));
    final mist = _paint(lighting.tone(115, 206));
    final sky = _paint(const Color(0xffcecece));
    void block(double x, double y, double w, double h, Paint paint) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);

    CelestialSkyResources().render(canvas, lighting);
    const base = 224.0;
    for (int i = 0; i < 18; i++) {
      final height = 28.0 + (i * 37) % 58;
      final x = 15.0 * i;
      block(x, base - height, 14, height, mist);
      block(x + 3, base - height - 4, 8, 4, mist);
    }
    for (final (x, w, h) in const <(double, double, double)>[
      (0, 15, 62),
      (17, 22, 97),
      (42, 14, 54),
      (58, 13, 41),
      (175, 14, 49),
      (191, 22, 109),
      (216, 14, 64),
      (232, 24, 88),
    ]) {
      final top = base - h;
      block(x, top, w, h, ink);
      block(x + 2, top + 2, w - 7, h - 2, shade);
      block(x + 3, top - 5, w - 6, 5, ink);
      if (h > 90) {
        block(x + 6, top - 10, w - 12, 5, shade);
        block(x + 10, top - 24, 2, 16, ink);
      }
      for (var y = top + 5; y < base - 4; y += 7) {
        for (var col = x + 3; col < x + w - 5; col += 5) {
          block(
            col,
            y,
            3,
            3,
            (col + y) % 4 < (lighting.isDay ? 1 : 2) ? ink : sky,
          );
        }
      }
    }
    for (int i = 0; i < 10; i++) {
      final x = 26.0 * i;
      final h = 12.0 + (i * 11) % 24;
      block(x, base - h, 25, h, ink);
      block(x + 1, base - h + 2, 23, h - 2, mist);
      block(x + 4, base - h + 5, 16, 4, shade);
      block(x + 9, base - 7, 6, 7, ink);
    }
    block(0, base, 256, 32, mist);
    block(0, base, 256, 3, ink);
    block(0, base + 14, 256, 18, shade);
    for (double x = 0; x < 256; x += 26) {
      block(x, base + 21, 14, 2, sky);
    }
  }

  static Paint _paint(Color color) =>
      Paint()
        ..color = color
        ..isAntiAlias = false;
}
