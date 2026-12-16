import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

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
    final clamped = value.clamp(0, 100);
    final filled = ((clamped / 100) * totalBlocks).round();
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

/// Framed compact vital card matching `Desing References/Prototipes/Captura de pantalla 2026-09-29 185328.png`.
class VitalMeterCard extends StatelessWidget {
  final String label;
  final int value;

  const VitalMeterCard({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final clamped = value.clamp(0, 100);
    const totalTicks = 10;
    final filledTicks = ((clamped / 100.0) * totalTicks).round();

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      decoration: BoxDecoration(
        border: Border.all(color: palette.foreground, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 14,
              color: palette.foreground,
              fontWeight: FontWeight.bold,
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
          const SizedBox(height: 2),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$clamped%',
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 15,
                color: palette.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
