import 'package:flutter/material.dart';
import '../../core/sprite_engine/kaiju_pixels.dart';
import '../../core/theme/app_palette.dart';

/// A still of the same specimen used in Room, without another game loop.
class KaijuPortrait extends StatelessWidget {
  const KaijuPortrait(this.type, {super.key});
  final String type;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(60),
    painter: _PortraitPainter(type, AppPalette.of(context)),
  );
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.type, this.palette);
  final String type;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / 128);
    KaijuPixels(
      canvas,
      type,
      ink: palette.foreground,
      paper: palette.background,
      scale: Color.lerp(palette.foreground, palette.background, 80 / 255)!,
      silver: Color.lerp(palette.foreground, palette.background, 160 / 255)!,
    ).draw();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PortraitPainter oldDelegate) =>
      type != oldDelegate.type || palette != oldDelegate.palette;
}
