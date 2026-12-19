import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../models/kaiju_state.dart';
import '../../../state/inventory_notifier.dart';
import 'system_controls.dart';
import 'customization_panel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, required this.onViewGrowth});
  final ValueChanged<KaijuInstance> onViewGrowth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeKaijuProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TerminalSectionHeader(title: 'Controls'),
            SystemControls(
              onViewGrowth: active == null ? null : () => onViewGrowth(active),
            ),
            const SizedBox(height: 12),
            const TerminalSectionHeader(title: 'Customize'),
            CustomizationPanel(activeNickname: active?.nickname),
          ],
        ),
      ),
    );
  }
}
