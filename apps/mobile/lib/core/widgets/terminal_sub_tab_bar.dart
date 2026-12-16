import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class TerminalSubTabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const TerminalSubTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Row(
      children: List.generate(tabs.length, (index) {
        final isSelected = index == selectedIndex;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 3.0,
              right: index == tabs.length - 1 ? 0 : 3.0,
            ),
            child: GestureDetector(
              onTap: () => onTabSelected(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                decoration: BoxDecoration(
                  color: isSelected ? palette.foreground : palette.surface,
                  border: Border.all(color: palette.foreground, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index].toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? palette.background : palette.foreground,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
