import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class SystemHeaderBar extends StatelessWidget {
  final String leftText;
  final String centerText;
  final String rightText;
  final bool highlightLeftValue;

  const SystemHeaderBar({
    super.key,
    required this.leftText,
    this.centerText = '0X4F92 // 1.0.4-BETA',
    this.rightText = '18:53:19',
    this.highlightLeftValue = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final style = TextStyle(
      fontFamily: 'VT323',
      fontSize: 16,
      color: palette.foreground,
      fontWeight: FontWeight.bold,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.foreground, width: 1.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              leftText.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(
                color: highlightLeftValue ? palette.accent : palette.foreground,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Text(centerText.toUpperCase(), style: style),
          ),
          Text(rightText.toUpperCase(), style: style),
        ],
      ),
    );
  }
}

class SystemFooterBar extends StatelessWidget {
  final String leftLabel;
  final String centerBadge;
  final String rightLabel;

  const SystemFooterBar({
    super.key,
    this.leftLabel = 'MEMORY: 48KB/64KB',
    this.centerBadge = 'SECURED_SESSION',
    this.rightLabel = 'PID: 8832',
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final style = TextStyle(
      fontFamily: 'VT323',
      fontSize: 14,
      color: palette.foreground,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(leftLabel.toUpperCase(), style: style),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 1.5),
            color: palette.foreground,
            child: Text(
              centerBadge.toUpperCase(),
              style: style.copyWith(
                color: palette.background,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(rightLabel.toUpperCase(), style: style),
        ],
      ),
    );
  }
}
