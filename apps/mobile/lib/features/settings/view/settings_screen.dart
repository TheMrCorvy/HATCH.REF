import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/terminal_sections.dart';
import '../../../core/widgets/system_header_bar.dart';
import '../../../core/widgets/terminal_sub_tab_bar.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/settings_notifier.dart';
import 'system_controls.dart';
import 'customization_panel.dart';

enum _SettingsTab {
  diagnostics('SYS_DIAG'),
  customize('CUSTOMIZE');

  const _SettingsTab(this.label);
  final String label;
}

class SettingsScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenEvoMgr;

  const SettingsScreen({
    super.key,
    required this.onOpenEvoMgr,
  });

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  _SettingsTab _selectedSubTab = _SettingsTab.diagnostics;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final activeKaiju = ref.watch(activeKaijuProvider);

    return Column(
      children: [
        SystemHeaderBar(
          leftText: 'SYS_DIAG: CONFIG_01',
          centerText: 'ROOT // ${activeKaiju?.nickname ?? "TITAN-01"}',
          rightText: '${settings.refreshRateHz}HZ',
        ),
        const TerminalStripe(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: TerminalSubTabBar(
            tabs: _SettingsTab.values
                .map((tab) => tab.label)
                .toList(growable: false),
            selectedIndex: _selectedSubTab.index,
            onTabSelected: (index) {
              ref.read(settingsProvider.notifier).triggerKeystrokeFeedback();
              setState(() {
                _selectedSubTab = _SettingsTab.values[index];
              });
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _selectedSubTab == _SettingsTab.diagnostics
                ? SystemControls(onOpenEvoMgr: widget.onOpenEvoMgr)
                : CustomizationPanel(activeNickname: activeKaiju?.nickname),
          ),
        ),
        const TerminalStripe(),
        const SystemFooterBar(
          leftLabel: 'HW_ID: 0X4F92-BETA',
          centerBadge: 'DIAG_MODE_ACTIVE',
          rightLabel: 'SESS_T: 824S',
        ),
      ],
    );
  }
}
