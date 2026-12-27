import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../plugins/executors/generic_customization_renderer.dart';
import '../../../state/settings_notifier.dart';
import 'boot_message_dialog.dart';

class CustomizationPanel extends ConsumerWidget {
  const CustomizationPanel({super.key, required this.activeNickname});
  final String? activeNickname;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controls = ref.read(settingsProvider.notifier);
    final registry = ref.watch(pluginRegistryProvider);
    final themes = registry.palettes;
    final presets = registry.greetings;
    return DefaultTextStyle(
      style: Theme.of(context).textTheme.bodySmall!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TerminalSectionHeader(title: 'Color theme'),
          Wrap(
            spacing: 8,
            children: [
              for (final theme in themes)
                RetroButton(
                  label: theme.displayName,
                  preview: GenericCustomizationRenderer.resolvePalette(
                    activePaletteId: theme.id,
                    palettePlugins: themes,
                  ),
                  style: RetroButtonStyle.choice,
                  isActive: settings.activePaletteId == theme.id,
                  onPressed: () {
                    controls.triggerKeystrokeFeedback();
                    controls.selectPalette(theme.id);
                  },
                ),
            ],
          ),
          const TerminalSectionHeader(title: 'Welcome message'),
          const Text('Shown when you open the game.'),
          const SizedBox(height: 6),
          Text(
            '“${settings.bootMessage}”',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children:
                presets.map((preset) {
                  final message = SettingsState.normalizeBootMessage(
                    preset.message,
                  );
                  return RetroButton(
                    label: preset.displayName,
                    style: RetroButtonStyle.choice,
                    isActive: settings.bootMessage == message,
                    onPressed: () => controls.updateBootMessage(message),
                  );
                }).toList(),
          ),
          const SizedBox(height: 8),
          RetroButton(
            label: 'Edit message',
            onPressed:
                () => showDialog<void>(
                  context: context,
                  builder:
                      (_) => BootMessageDialog(
                        initialMessage: settings.bootMessage,
                      ),
                ),
          ),
          const TerminalSectionHeader(title: 'Kaiju name'),
          Text(
            activeNickname == null
                ? 'No kaiju yet.'
                : '$activeNickname (assigned automatically)',
          ),
          const SizedBox(height: 14),
          RetroButton(
            label: 'Reset all settings',
            onPressed: controls.revertToDefaults,
          ),
        ],
      ),
    );
  }
}
