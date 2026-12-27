import 'dart:ui';
import '../core/sprite_engine/room_lighting.dart';
import 'city/city_frame.dart';

/// All scene plugins draw in local stage pixels before the shared Bayer pass.
class SceneArt {
  SceneArt(
    this.canvas,
    this.light, {
    this.doorOpen = 0,
    this.visibleHeight = 256,
    this.city = const CityFrame(),
  });
  final Canvas canvas;
  final RoomLighting light;
  final CityFrame city;
  final double doorOpen, visibleHeight;
  final _paint = Paint()..isAntiAlias = false;

  void block(double x, double y, double w, double h, Color tone) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), _paint..color = tone);
  }

  // Clipped corners stay chunky even at the smallest viewport size.
  void bevel(double x, double y, double w, double h, double cut, Color tone) {
    block(x + cut, y, w - cut * 2, h, tone);
    block(x, y + cut, w, h - cut * 2, tone);
  }
}
