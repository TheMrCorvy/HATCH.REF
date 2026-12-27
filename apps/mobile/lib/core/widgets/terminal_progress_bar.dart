import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

({int percent, int filled}) _measureMeter(int value, int ticks) {
  final percent = value.clamp(0, 100);
  return (percent: percent, filled: (percent * ticks / 100).round());
}

/// Standard horizontal ASCII/block stat meter (`VITALS.HUNGER [████████░░] 80%`).
class TerminalProgressBar extends StatelessWidget {
  final String label;
  final int value; // 0 to 100
  final int totalBlocks;

  const TerminalProgressBar({
    super.key,
    required this.label,
    required this.value,
    this.totalBlocks = 10,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final (percent: clamped, :filled) = _measureMeter(value, totalBlocks);
    final empty = totalBlocks - filled;
    final bar = '█' * filled + '░' * empty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 17,
                color: palette.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              '[$bar] $clamped%',
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 17,
                color: palette.foreground,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Framed vital reading with a segmented meter.
class VitalMeterCard extends StatelessWidget {
  final String label;
  final int value;

  const VitalMeterCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    const totalTicks = 10;
    final (percent: clamped, filled: filledTicks) = _measureMeter(
      value,
      totalTicks,
    );
    const fontSize = 16.0;
    final style = Theme.of(
      context,
    ).textTheme.labelLarge!.copyWith(fontSize: fontSize);
    // Reserve one line even when a long label scales down, keeping the bars level.
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(fontSize) *
        (style.height ?? 1.1);

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      decoration: BoxDecoration(
        border: Border.all(color: palette.foreground, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: lineHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 4,
              children: [
                Flexible(
                  flex: 2,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label.toUpperCase(), style: style),
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$clamped%',
                      style: style.copyWith(color: palette.accent),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: List.generate(totalTicks, (i) {
              final isFilled = i < filledTicks;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: const EdgeInsets.only(right: 1.5),
                  decoration: BoxDecoration(
                    color: isFilled ? palette.foreground : Colors.transparent,
                    border: Border.all(color: palette.foreground, width: 0.8),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
