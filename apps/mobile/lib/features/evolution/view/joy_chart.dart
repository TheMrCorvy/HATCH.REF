import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';

/// Illustrative values only. The offline prototype keeps no daily history.
class JoyChart extends StatelessWidget {
  const JoyChart({super.key});

  static const _sample = [
    ('Mon', 50),
    ('Tue', 65),
    ('Wed', 65),
    ('Thu', 90),
    ('Fri', 95),
    ('Sat', 75),
    ('Sun', 70),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final label = Theme.of(context).textTheme.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (day, joy) in _sample)
          Expanded(
            child: Semantics(
              label: '$day, $joy percent joy',
              excludeSemantics: true,
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('$joy%', style: label),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    height: 90,
                    child: FractionallySizedBox(
                      widthFactor: 0.58,
                      heightFactor: joy / 100,
                      alignment: Alignment.bottomCenter,
                      child: ColoredBox(color: palette.accent),
                    ),
                  ),
                  Container(height: 2, color: palette.foreground),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(day, style: label),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
