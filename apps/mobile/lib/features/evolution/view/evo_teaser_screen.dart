import 'package:flutter/material.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../models/kaiju_state.dart';
import '../../shared/stat_row.dart';
import 'evolution_panel.dart';
import 'joy_chart.dart';

class EvoTeaserScreen extends StatelessWidget {
  const EvoTeaserScreen({
    super.key,
    required this.kaiju,
    required this.onReturn,
  });
  final KaijuInstance kaiju;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final type = getKaijuDefinition(kaiju.kaijuType.value).displayName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Text(kaiju.nickname, style: theme.titleLarge),
                const SizedBox(height: 4),
                Text('Type: $type'),
                const SizedBox(height: 14),
                EvolutionPanel(
                  title: 'Growth stage: ${phaseName(kaiju.agePhase)}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GrowthTimeline(phase: kaiju.agePhase),
                      const SizedBox(height: 8),
                      Text(
                        'Growth is a preview. Your kaiju stays at this stage for now.',
                        style: theme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                EvolutionPanel(
                  title: 'How your kaiju feels now',
                  child: Column(
                    children: [
                      StatRow('Fullness', '${kaiju.hunger}%'),
                      const DottedDivider(),
                      StatRow('Energy', '${kaiju.energy}%'),
                      const DottedDivider(),
                      StatRow('Joy', '${kaiju.happiness}%'),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const EvolutionPanel(
                  title: 'Joy over a week (example)',
                  child: JoyChart(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          RetroButton(label: 'Back', onPressed: onReturn),
        ],
      ),
    );
  }
}
