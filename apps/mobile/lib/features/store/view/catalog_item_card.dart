import 'package:flutter/material.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/widgets/retro_button.dart';
import '../../shared/terminal_sections.dart';
import '../../shared/kaiju_portrait.dart';

class CatalogItemCard extends StatelessWidget {
  const CatalogItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onSelect,
    required this.onPrice,
  });

  final KaijuDefinition item;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      selected: isSelected,
      container: true,
      explicitChildNodes: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onSelect,
        child: SpecimenCard(
          highlighted: isSelected,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  KaijuPortrait(item.kaijuType),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(item.displayName, style: theme.titleMedium),
                  ),
                  const SizedBox(width: 6),
                  RetroButton(
                    label: '${item.priceCredits} CR',
                    semanticLabel:
                        'Buy ${item.displayName} for ${item.priceCredits} credits',
                    style: RetroButtonStyle.choice,
                    isInverted: true,
                    onPressed: onPrice,
                  ),
                ],
              ),
              if (isSelected) ...[
                const SizedBox(height: 10),
                Text(item.traitsDescription, style: theme.bodyMedium),
                const SizedBox(height: 6),
                Text(
                  'Your kaiju gets a name when you acquire it.',
                  style: theme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
