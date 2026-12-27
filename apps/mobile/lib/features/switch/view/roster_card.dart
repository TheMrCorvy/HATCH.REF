import 'package:flutter/material.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../models/kaiju_state.dart';
import '../../shared/terminal_sections.dart';
import '../../shared/kaiju_portrait.dart';

class RosterCard extends StatelessWidget {
  const RosterCard({
    super.key,
    required this.kaiju,
    required this.isActive,
    required this.onDeploy,
    required this.onViewGrowth,
  });

  final KaijuInstance kaiju;
  final bool isActive;
  final VoidCallback onDeploy;
  final VoidCallback onViewGrowth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final type = getKaijuDefinition(kaiju.kaijuType.value).displayName;
    return SpecimenCard(
      highlighted: isActive,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KaijuPortrait(kaiju.kaijuType.value),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(kaiju.nickname, style: theme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Type: $type'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DefaultTextStyle(
            style: theme.bodySmall!,
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text('Fullness: ${kaiju.hunger}%'),
                Text('Energy: ${kaiju.energy}%'),
                Text('Joy: ${kaiju.happiness}%'),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            children: [
              RetroButton(
                label: isActive ? 'Deployed' : 'Deploy',
                onPressed: isActive ? null : onDeploy,
              ),
              RetroButton(label: 'View growth', onPressed: onViewGrowth),
            ],
          ),
        ],
      ),
    );
  }
}
