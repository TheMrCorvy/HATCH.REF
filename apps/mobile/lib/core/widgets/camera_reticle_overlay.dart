import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

/// The frame reserves space for its marks even while the child scrolls.
/// Only an optional background scene can paint into the corner gutters.
class CameraReticleOverlay extends StatelessWidget {
  const CameraReticleOverlay({super.key, required this.child, this.background});
  final Widget child;
  final Widget? background;

  @override
  Widget build(BuildContext context) {
    final ink = AppPalette.of(context).foreground;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: ink, width: 1.5)),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: CustomPaint(
          foregroundPainter: _Corners(ink),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (background != null) Positioned.fill(child: background!),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ClipRect(child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Corners extends CustomPainter {
  const _Corners(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 32) return;
    final paint =
        Paint()
          ..color = ink
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;
    final path = Path();
    for (final dx in [-1, 1]) {
      for (final dy in [-1, 1]) {
        final x = dx == 1 ? 5.0 : size.width - 5;
        final y = dy == 1 ? 5.0 : size.height - 5;
        path
          ..moveTo(x + dx * 8, y)
          ..lineTo(x, y)
          ..lineTo(x, y + dy * 8);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_Corners oldDelegate) => ink != oldDelegate.ink;
}
