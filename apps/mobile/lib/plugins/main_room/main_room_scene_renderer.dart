import 'package:flutter/material.dart';
import '../../core/sprite_engine/room_lighting.dart';

class MainRoomSceneRenderer {
  const MainRoomSceneRenderer._();

  static void render(
    Canvas canvas,
    RoomLighting lighting, {
    double doorOpen = 0,
  }) {
    final wall = _paint(lighting.tone(214, 74));
    final panel = _paint(lighting.tone(232, 100));
    final dark = _paint(const Color(0xff181818));
    final floor = _paint(lighting.tone(132, 40));
    final light = _paint(const Color(0xffeeeeee));
    void block(double x, double y, double w, double h, Paint paint) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);

    block(0, 0, 256, 256, wall);
    block(0, 0, 256, 5, dark);
    // Window and sill: a broad 128-pixel furnishing, matching the kaiju scale.
    block(24, 34, 128, 68, dark);
    block(29, 39, 118, 58, light);
    block(34, 44, 108, 48, lighting.isDay ? panel : dark);
    block(85, 44, 5, 48, dark);
    block(34, 65, 108, 4, dark);
    block(18, 101, 140, 7, dark);
    // Desk, legs, and a small terminal on the right.
    block(120, 142, 128, 10, dark);
    block(124, 152, 7, 16, dark);
    block(236, 152, 7, 16, dark);
    block(160, 100, 64, 38, dark);
    block(164, 104, 56, 30, panel);
    block(0, 211, 256, 45, floor);
    block(0, 211, 256, 5, dark);
    // Bed is kaiju-width; the sleeping pose rests on its mattress.
    block(64, 169, 128, 45, dark);
    block(70, 175, 116, 31, light);
    block(74, 180, 42, 20, panel);
    block(64, 210, 10, 12, dark);
    block(182, 210, 10, 12, dark);
    // Door on the left, with knob kept visible in the closed room state.
    block(3, 116, 43, 95, dark);
    final doorWidth = 33 * (1 - doorOpen.clamp(0, 1) * 0.82);
    block(8, 121, doorWidth, 85, panel);
    block(32, 165, 4, 4, dark);
  }

  static Paint _paint(Color color) =>
      Paint()
        ..color = color
        ..isAntiAlias = false;
}
