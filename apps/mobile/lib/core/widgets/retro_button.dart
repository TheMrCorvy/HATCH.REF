import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class RetroButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool disabled;
  final bool isActive;
  final bool isInverted;
  final bool includePromptArrow;
  final IconData? topIcon;
  final EdgeInsetsGeometry padding;

  const RetroButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.disabled = false,
    this.isActive = false,
    this.isInverted = false,
    this.includePromptArrow = true,
    this.topIcon,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    final Color bgColor;
    final Color fgColor;
    final Color borderColor;

    if (disabled) {
      bgColor = palette.background;
      fgColor = palette.disabled;
      borderColor = palette.disabled;
    } else if (isInverted) {
      bgColor = palette.foreground;
      fgColor = palette.background;
      borderColor = palette.foreground;
    } else if (isActive) {
      bgColor = palette.surface;
      fgColor = palette.accent;
      borderColor = palette.accent;
    } else {
      bgColor = palette.surface;
      fgColor = palette.foreground;
      borderColor = palette.foreground;
    }

    final formattedLabel = includePromptArrow
        ? '[ > ${label.toUpperCase()} ]'
        : '[ ${label.toUpperCase()} ]';

    return Material(
      color: bgColor,
      child: InkWell(
        onTap: disabled ? null : onPressed,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 1.5),
          ),
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (topIcon != null) ...[
                Icon(topIcon, size: 18, color: fgColor),
                const SizedBox(height: 2),
              ],
              Text(
                formattedLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 18,
                  color: fgColor,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
