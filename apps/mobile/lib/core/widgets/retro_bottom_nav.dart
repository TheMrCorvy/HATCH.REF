import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

enum AppTab {
  room('01:ROOM'),
  shop('02:SHOP'),
  swap('03:SWAP'),
  settings('04:CONF');

  const AppTab(this.label);
  final String label;
}

class RetroBottomNav extends StatelessWidget {
  final AppTab currentTab;
  final ValueChanged<AppTab> onTabChanged;

  const RetroBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(
          top: BorderSide(color: palette.foreground, width: 1.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: AppTab.values.map((tab) {
          final isSelected = currentTab == tab;
          final label = tab.label;

          return Expanded(
              child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTabChanged(tab),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 4.0),
                    color: isSelected ? palette.foreground : Colors.transparent,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '[$label]',
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 17,
                          color: isSelected
                              ? palette.background
                              : palette.foreground,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )));
        }).toList(),
      ),
    );
  }
}
