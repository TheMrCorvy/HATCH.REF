import 'dart:ui';
import 'room_lighting.dart';

/// Shared pixel-art sky for the city and the space above the room.
class CelestialSkyResources {
  final _sky = Paint()..isAntiAlias = false;
  final _cloud = Paint()..isAntiAlias = false;
  final _disc = Paint()..isAntiAlias = false;
  final _star = Paint()..isAntiAlias = false;

  void render(Canvas canvas, RoomLighting light, {double visibleHeight = 256}) {
    _sky.color = light.sky;
    _cloud.color = light.tone(92, 206);
    _disc.color = light.isDay ? light.tone(45, 112) : light.tone(255, 255);
    _star.color = light.tone(255, 255);
    void block(double x, double y, double w, double h, Paint paint) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);

    block(0, 0, 256, 256, _sky);
    if (!light.isDay) _drawStars(block, light);
    // Fit the arc in a short sky without flattening the sun or crescent.
    final arcScale = (visibleHeight / RoomLighting.horizonY).clamp(0.0, 1.0);
    _drawCelestialDisc(block, light, (light.y * arcScale).roundToDouble());
    if (light.isDay) _drawDayClouds(block);
  }

  void _drawStars(
    void Function(double, double, double, double, Paint) block,
    RoomLighting light,
  ) {
    for (int i = 0; i < 32; i++) {
      final x = (13 + i * 73 % 235).toDouble();
      final y = (9 + i * 41 % 108).toDouble();
      block(x, y, 2, 2, _star);
      if (i % 7 == 0) {
        block(x - 2, y, 6, 2, _star);
        block(x, y - 2, 2, 6, _star);
      }
    }
    // Two short diagonal streaks read as shooting stars and drift by night phase.
    final drift = light.progress * 36;
    for (final (x, y) in const <(double, double)>[(28, 52), (146, 30)]) {
      final start = (x + drift) % 238;
      block(start, y, 13, 2, _star);
      block(start + 9, y + 2, 5, 2, _star);
      block(start + 12, y + 4, 2, 2, _star);
    }
  }

  void _drawCelestialDisc(
    void Function(double, double, double, double, Paint) block,
    RoomLighting light,
    double centerY,
  ) {
    for (final (row, radius)
        in const <double>[
          8,
          13,
          17,
          20,
          22,
          23,
          24,
          25,
          25,
          24,
          23,
          22,
          20,
          17,
          13,
          8,
        ].indexed) {
      block(
        light.x - radius,
        centerY - 24 + row * 3,
        radius * 2,
        light.isDay && row > 8 ? 2 : 3,
        _disc,
      );
    }
    if (light.isDay) return;
    for (final (row, radius)
        in const <double>[
          6,
          11,
          14,
          17,
          19,
          20,
          21,
          21,
          20,
          19,
          17,
          14,
          11,
          6,
        ].indexed) {
      block(light.x + 10 - radius, centerY - 25 + row * 3, radius * 2, 3, _sky);
    }
  }

  void _drawDayClouds(
    void Function(double, double, double, double, Paint) block,
  ) {
    for (final (x, y) in const <(double, double)>[
      (16, 57),
      (120, 68),
      (198, 38),
    ]) {
      block(x, y, 46, 2, _cloud);
      block(x + 9, y - 3, 26, 3, _cloud);
      block(x + 15, y - 6, 10, 3, _cloud);
      block(x + 20, y + 4, 32, 1, _disc);
    }
    for (final (x, y) in const <(double, double)>[
      (74, 82),
      (89, 76),
      (97, 88),
    ]) {
      block(x, y, 4, 1, _disc);
      block(x + 4, y + 1, 2, 2, _disc);
      block(x + 6, y, 4, 1, _disc);
    }
  }
}
