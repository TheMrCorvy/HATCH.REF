import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

/// Renders diagonal 45-degree caution stripes using active AppPalette tokens.
class HazardStripeDecoration extends StatelessWidget {
  final double height;
  final bool isEmergency;

  const HazardStripeDecoration({
    super.key,
    this.height = 12.0,
    this.isEmergency = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final stripeColor = isEmergency ? palette.emergency : palette.foreground;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(
        child: CustomPaint(
          painter: _HazardStripePainter(
            stripeColor: stripeColor,
            backgroundColor: palette.background,
          ),
        ),
      ),
    );
  }
}

class _HazardStripePainter extends CustomPainter {
  final Color stripeColor;
  final Color backgroundColor;

  const _HazardStripePainter({
    required this.stripeColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final fgPaint =
        Paint()
          ..color = stripeColor
          ..style = PaintingStyle.fill;

    const double stripeWidth = 10.0;
    const double gapWidth = 10.0;
    const double step = stripeWidth + gapWidth;

    for (double x = -size.height; x < size.width + size.height; x += step) {
      final path =
          Path()
            ..moveTo(x, size.height)
            ..lineTo(x + stripeWidth, size.height)
            ..lineTo(x + stripeWidth + size.height, 0)
            ..lineTo(x + size.height, 0)
            ..close();
      canvas.drawPath(path, fgPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HazardStripePainter oldDelegate) {
    return oldDelegate.stripeColor != stripeColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
