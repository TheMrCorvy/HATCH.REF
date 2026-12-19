import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../models/age_phase.dart';

class EvolutionPanel extends StatelessWidget {
  const EvolutionPanel({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.foreground, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

String phaseName(AgePhase phase) => phase.label[0] + phase.name.substring(1);

class GrowthTimeline extends StatelessWidget {
  const GrowthTimeline({super.key, required this.phase});
  final AgePhase phase;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        for (final stage in AgePhase.values)
          Expanded(
            child: Semantics(
              selected: stage == phase,
              child: Container(
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 9),
                decoration: BoxDecoration(
                  color:
                      stage == phase ? palette.foreground : palette.background,
                  border: Border.all(color: palette.foreground),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    phaseName(stage),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color:
                          stage == phase
                              ? palette.background
                              : palette.foreground,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
