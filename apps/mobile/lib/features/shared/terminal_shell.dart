import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/lcd_grid_background.dart';
import '../../core/widgets/retro_bottom_nav.dart';
import '../../core/widgets/system_header_bar.dart';
import '../../core/widgets/terminal_log_panel.dart';
import '../../state/inventory_notifier.dart';
import '../../state/kaiju_state_notifier.dart';
import '../../state/settings_notifier.dart';
import 'terminal_sections.dart';

class TerminalShell extends ConsumerWidget {
  const TerminalShell({
    super.key,
    required this.tab,
    required this.onSelect,
    required this.preview,
    required this.child,
  });

  final AppTab tab;
  final ValueChanged<AppTab> onSelect;
  final bool preview;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inRoom = !preview && tab == AppTab.room;
    final showCredits = !preview && (tab == AppTab.room || tab == AppTab.shop);
    final showLogs = !preview && tab != AppTab.settings;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: LcdGridBackground(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showCredits)
                SystemHeaderBar(
                  credits: ref.watch(creditsProvider),
                  showPid: inRoom,
                ),
              if (!preview) const TerminalStripe(),
              Expanded(child: child),
              if (showLogs)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: TerminalLogPanel(
                    logs: ref.watch(
                      gameStateProvider.select((s) => s.terminalLogs),
                    ),
                  ),
                ),
              const TerminalStripe(),
              if (!inRoom) const SystemFooterBar(),
              RetroBottomNav(
                currentTab: tab,
                onTabChanged: (next) {
                  ref
                      .read(settingsProvider.notifier)
                      .triggerKeystrokeFeedback();
                  onSelect(next);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
