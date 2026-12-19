import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/retro_button.dart';
import '../../shared/stat_row.dart';

class StepControl extends StatelessWidget {
  const StepControl({
    super.key,
    required this.label,
    required this.valueText,
    required this.decrease,
    required this.increase,
    required this.fraction,
    required this.hint,
  });

  final String label;
  final String valueText;
  final String hint;
  final VoidCallback decrease;
  final VoidCallback increase;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatRow(label, valueText),
          const SizedBox(height: 5),
          Row(
            children: [
              RetroButton(
                label: '-',
                semanticLabel: 'Decrease $label',
                onPressed: fraction > 0 ? decrease : null,
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  height: 12,
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.foreground),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction.clamp(0, 1),
                    child: ColoredBox(color: palette.foreground),
                  ),
                ),
              ),
              RetroButton(
                label: '+',
                semanticLabel: 'Increase $label',
                onPressed: fraction < 1 ? increase : null,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(hint, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
