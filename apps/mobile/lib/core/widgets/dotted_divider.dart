import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class DottedDivider extends StatelessWidget {
  final double height;

  const DottedDivider({super.key, this.height = 12.0});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _DottedLinePainter(
            color: palette.foreground.withValues(alpha: 0.55)),
      ),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  final Color color;

  const _DottedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    final y = size.height / 2;
    for (double x = 0; x < size.width; x += 4.0) {
      canvas.drawLine(Offset(x, y), Offset(x + 2.0, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class TerminalSectionHeader extends StatelessWidget {
  final String title;

  const TerminalSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: palette.foreground,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 1.5,
              color: palette.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
