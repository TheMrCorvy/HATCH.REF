import 'package:flutter/rendering.dart';
import 'celestial_sky_resources.dart';
import 'room_lighting.dart';

/// The city already draws its sun or moon inside the square. The room
/// uses the space above its roof for that same sky.
class UpperSky extends CustomPainter {
  const UpperSky(this.light, {this.showCelestials = false});
  final RoomLighting light;
  final bool showCelestials;
  static final _sky = CelestialSkyResources();

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height - size.width;
    if (height <= 0 || size.width <= 0) return;
    final paint =
        Paint()
          ..isAntiAlias = false
          ..color = light.sky;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, height + 1), paint);
    final pixel = size.width / 256;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, height));
    canvas.scale(pixel);
    if (showCelestials) {
      _sky.render(canvas, light, visibleHeight: height / pixel);
    } else if (light.isDay) {
      paint.color = light.tone(92, 206);
      for (final (x, y) in const [(168.0, 31.0), (32.0, 71.0)]) {
        canvas.drawRect(Rect.fromLTWH(x, y, 43, 2), paint);
        canvas.drawRect(Rect.fromLTWH(x + 8, y - 3, 22, 3), paint);
      }
    } else {
      paint.color = light.tone(255, 255);
      for (int i = 0; i < height / pixel / 5; i++) {
        final x = 9.0 + (i * 89 % 240);
        final y = (i * 43) % (height / pixel);
        canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(UpperSky oldDelegate) =>
      oldDelegate.light != light ||
      oldDelegate.showCelestials != showCelestials;
}
