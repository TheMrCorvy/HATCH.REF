import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';

class EvolutionPanel extends StatelessWidget {
  const EvolutionPanel({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            border: Border.all(color: palette.foreground, width: 1.2)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: palette.accent)),
          const SizedBox(height: 6),
          child
        ]));
  }
}

class GrowthTimeline extends StatelessWidget {
  const GrowthTimeline({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    const phases = [
      ('PHASE:01', 'BABY'),
      ('PHASE:02', 'CHILD'),
      ('PHASE:03', 'YOUNG'),
      ('PHASE:04', 'ADULT'),
      ('PHASE:05', 'ELDER'),
    ];

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        runSpacing: 8,
        alignment: WrapAlignment.spaceAround,
        children: List.generate(phases.length, (i) {
          final isCurrent = phases[i].$2 == 'CHILD';
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '[${phases[i].$1}]',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 13,
                  color: isCurrent ? palette.accent : palette.foreground,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              Text(
                phases[i].$2,
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 15,
                  color: isCurrent ? palette.accent : palette.foreground,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
