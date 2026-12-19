import 'package:flutter/rendering.dart';
import 'room_lighting.dart';

/// Continues the 256-square room above the stage on portrait phones.
class UpperSky extends CustomPainter {
  const UpperSky(this.light);
  final RoomLighting light;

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
    canvas.scale(pixel);
    if (light.isDay) {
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
  bool shouldRepaint(UpperSky oldDelegate) => oldDelegate.light != light;
}
