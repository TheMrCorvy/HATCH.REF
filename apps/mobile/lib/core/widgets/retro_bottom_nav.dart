import 'package:flutter/material.dart';
import '../theme/app_palette.dart';
import 'retro_button.dart';
import 'terminal_sub_tab_bar.dart';

enum AppTab {
  room('ROOM'),
  shop('SHOP'),
  swap('SWAP'),
  settings('CONF');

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
        border: Border(top: BorderSide(color: palette.foreground, width: 1.5)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TerminalSubTabBar(
        tabs: [for (final tab in AppTab.values) tab.label],
        style: RetroButtonStyle.navigation,
        selectedIndex: currentTab.index,
        onTabSelected: (index) => onTabChanged(AppTab.values[index]),
      ),
    );
  }
}
