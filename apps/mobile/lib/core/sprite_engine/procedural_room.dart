import 'package:flame/components.dart';
import 'room_lighting.dart';
import 'room_sky.dart';
import 'package:flutter/material.dart';

// Virtual pixels on the default 256-square stage. Feet sit just over the curb.
const roomFloor = 224.0;
Vector2 roomAnchor() => Vector2(128, roomFloor - 44);

class ProceduralScenarioLayerComponent extends PositionComponent {
  final String layerKey;
  final _backdrop = RoomSky();
  RoomLighting lighting = const RoomLighting.noon();

  ProceduralScenarioLayerComponent({
    required this.layerKey,
    required super.position,
    required super.size,
    required super.priority,
  });

  // Grayscale inputs for the Bayer filter, independent of the selected palette.
  final _ink =
      Paint()
        ..color = const Color(0xFF151515)
        ..isAntiAlias = false;
  final _shade =
      Paint()
        ..color = const Color(0xFF787878)
        ..isAntiAlias = false;
  final _mist =
      Paint()
        ..color = const Color(0xFFCECECE)
        ..isAntiAlias = false;
  final _sky =
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..isAntiAlias = false;

  @override
  void render(Canvas canvas) {
    if (!['wall', 'bg', 'room'].any(layerKey.contains)) return;
    void block(double x, double y, double w, double h, Paint paint) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);

    _backdrop.render(canvas, lighting);
    _shade.color = lighting.tone(84, 120);
    _mist.color = lighting.tone(115, 206);
    const base = roomFloor;
    // The distant rooftops leave open sky behind the head and dorsal plates.
    for (int i = 0; i < 18; i++) {
      final height = 28.0 + (i * 37) % 58;
      final x = 15.0 * i;
      block(x, base - height, 14, height, _mist);
      block(x + 3, base - height - 4, 8, 4, _mist);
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
      block(x, top, w, h, _ink);
      block(x + 2, top + 2, w - 7, h - 2, _shade);
      block(x + 3, top - 5, w - 6, 5, _ink);
      if (h > 90) {
        block(x + 6, top - 10, w - 12, 5, _shade);
        block(x + 10, top - 24, 2, 16, _ink);
        block(x + 9, top - 25, 4, 3, _ink);
      }
      for (var y = top + 5; y < base - 4; y += 7) {
        for (var col = x + 3; col < x + w - 5; col += 5) {
          block(
            col,
            y,
            3,
            3,
            (col + y) % 4 < (lighting.isDay ? 1 : 2) ? _ink : _sky,
          );
        }
      }
    }

    // Low foreground buildings and the striped street below the skyline.
    for (int i = 0; i < 10; i++) {
      final x = 26.0 * i;
      final h = 12.0 + (i * 11) % 24;
      block(x, base - h, 25, h, _ink);
      block(x + 1, base - h + 2, 23, h - 2, _mist);
      block(x + 4, base - h + 5, 16, 4, _shade);
      block(x + 9, base - 7, 6, 7, _ink);
    }
    // The containment bed occupies the left edge of the sidewalk.
    block(9, base - 17, 50, 17, _ink);
    block(12, base - 15, 44, 10, _sky);
    block(13, base - 10, 42, 5, _mist);
    block(14, base - 13, 11, 3, _shade);
    block(0, base, 256, 32, _mist);
    block(0, base, 256, 3, _ink);
    block(0, base + 14, 256, 18, _shade);
    for (double x = 0; x < 256; x += 26) {
      block(x, base + 21, 14, 2, _sky);
    }
  }
}
