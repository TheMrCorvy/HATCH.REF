import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';

class StepControl extends StatelessWidget {
  final String label;
  final String valueText;
  final String leftButton;
  final String rightButton;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final double fraction;
  const StepControl({
    super.key,
    required this.label,
    required this.valueText,
    required this.leftButton,
    required this.rightButton,
    required this.onLeft,
    required this.onRight,
    required this.fraction,
  });
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final clamped = fraction.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 16,
                  color: palette.foreground,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueText,
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: palette.foreground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            GestureDetector(
              onTap: onLeft,
              child: Text(
                '[ $leftButton ]',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: palette.foreground,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final thumbX = (constraints.maxWidth - 14.0) * clamped;
                  return SizedBox(
                    height: 22,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: palette.foreground,
                              width: 1.2,
                            ),
                          ),
                        ),
                        Positioned(
                          left: thumbX,
                          child: Container(
                            width: 14,
                            height: 20,
                            color: palette.foreground,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onRight,
              child: Text(
                '[ $rightButton ]',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: palette.foreground,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
