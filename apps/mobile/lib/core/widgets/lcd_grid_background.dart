import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

/// Wraps a screen in the signature LCD dot-matrix grid texture and double terminal border.
class LcdGridBackground extends StatelessWidget {
  final Widget child;
  final bool showOuterFrame;

  const LcdGridBackground({
    super.key,
    required this.child,
    this.showOuterFrame = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      color: palette.background,
      child: CustomPaint(
        painter: _LcdGridPainter(
          gridColor: palette.foreground.withValues(alpha: 0.06),
        ),
        child:
            showOuterFrame
                ? Container(
                  margin: const EdgeInsets.all(6.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.foreground, width: 2.0),
                  ),
                  padding: const EdgeInsets.all(2.0),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: palette.foreground, width: 1.0),
                    ),
                    child: child,
                  ),
                )
                : child,
      ),
    );
  }
}

class _LcdGridPainter extends CustomPainter {
  final Color gridColor;

  const _LcdGridPainter({required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = gridColor
          ..strokeWidth = 1.0;

    const double step = 6.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LcdGridPainter oldDelegate) {
    return oldDelegate.gridColor != gridColor;
  }
}
