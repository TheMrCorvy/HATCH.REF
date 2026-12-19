import 'package:flutter/material.dart';
import 'retro_button.dart';

class TerminalSubTabBar extends StatelessWidget {
  const TerminalSubTabBar({
    super.key,
    required this.tabs,
    this.style = RetroButtonStyle.choice,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  final List<String> tabs;
  final RetroButtonStyle style;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: [
      for (final (index, label) in tabs.indexed) ...[
        if (index > 0) const SizedBox(width: 4),
        Flexible(
          child: RetroButton(
            label: label,
            style: style,
            isActive: index == selectedIndex,
            onPressed: () => onTabSelected(index),
          ),
        ),
      ],
    ],
  );
}
