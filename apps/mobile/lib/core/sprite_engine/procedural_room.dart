import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class ProceduralScenarioLayerComponent extends PositionComponent {
  final String layerKey;

  ProceduralScenarioLayerComponent({
    required this.layerKey,
    required Vector2 position,
    required Vector2 size,
    required int priority,
  }) : super(position: position, size: size, priority: priority);

  final _lightBg = Paint()
    ..color = const Color(0xFFE8E4D5)
    ..isAntiAlias = false;
  final _midShade = Paint()
    ..color = const Color(0xFF888888)
    ..isAntiAlias = false;
  final _darkInk = Paint()
    ..color = const Color(0xFF141512)
    ..isAntiAlias = false;

  @override
  void render(Canvas canvas) {
    const double px = 4.0; // Chunky 4x4 virtual pixel blocks on 256x256 canvas

    if (layerKey.contains('wall') ||
        layerKey.contains('bg') ||
        layerKey.contains('room')) {
      // Fill light background
      canvas.drawRect(Offset.zero & size.toSize(), _lightBg);

      canvas.drawRect(const Rect.fromLTWH(0, 196, 256, 60), _midShade);
      canvas.drawRect(const Rect.fromLTWH(0, 192, 256, px), _darkInk);

      // Left: Oversized containment bed & industrial pipe
      canvas.drawRect(const Rect.fromLTWH(12, 168, 52, 24), _darkInk);
      canvas.drawRect(const Rect.fromLTWH(16, 172, 44, 12), _midShade);

      // Right: Oversized study desk & skyline buildings
      const buildingHeights = [44.0, 68.0, 36.0, 84.0, 56.0, 64.0];
      for (int i = 0; i < buildingHeights.length; i++) {
        final bx = 160.0 + i * 15.0;
        final bh = buildingHeights[i];
        final by = 192.0 - bh;
        canvas.drawRect(Rect.fromLTWH(bx, by, 12.0, bh), _darkInk);
        // Building lit windows
        for (double wy = by + 6; wy < 186; wy += 8) {
          canvas.drawRect(Rect.fromLTWH(bx + 3, wy, 3, 4), _lightBg);
          canvas.drawRect(Rect.fromLTWH(bx + 7, wy, 3, 4), _lightBg);
        }
      }
    }
  }
}
