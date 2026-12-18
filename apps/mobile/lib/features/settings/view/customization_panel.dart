import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../plugins/executors/generic_customization_renderer.dart';
import '../../../plugins/models/customization_plugin_config.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../state/settings_notifier.dart';
import 'boot_message_dialog.dart';

class CustomizationPanel extends ConsumerWidget {
  final String? activeNickname;
  const CustomizationPanel({super.key, required this.activeNickname});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final palette = AppPalette.of(context);
    final registry = ref.watch(pluginRegistryProvider);
    final palettePlugins =
        registry.getCustomizationsByCategory(CustomizationCategory.palette);
    final bootMsgPlugins =
        registry.getCustomizationsByCategory(CustomizationCategory.bootMessage);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TerminalSectionHeader(title: 'SELECT_THEME (PALETTE PLUGIN)'),
          ...palettePlugins.map((plugin) {
            final isSelected = settings.activePaletteId == plugin.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: GestureDetector(
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .triggerKeystrokeFeedback();
                  ref.read(settingsProvider.notifier).selectPalette(plugin.id);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 8.0,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? palette.surface : palette.background,
                    border: Border.all(
                      color: palette.foreground,
                      width: isSelected ? 2.0 : 1.0,
                    ),
                  ),
                  child: Text(
                    '[${isSelected ? "X" : " "}] ${plugin.displayName}',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? palette.accent : palette.foreground,
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          const TerminalSectionHeader(title: 'CONFIGURE_BOOT_SEQUENCE'),
          Container(
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              border: Border.all(color: palette.foreground, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MSG: "${settings.bootMessage}"',
                  style: TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 16,
                    color: palette.foreground,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...bootMsgPlugins.map((preset) {
                      final message = SettingsState.normalizeBootMessage(
                          GenericCustomizationRenderer.resolveBootMessage(
                              preset));
                      return RetroButton(
                        label: preset.displayName,
                        isActive: settings.bootMessage == message,
                        onPressed: () {
                          ref
                              .read(settingsProvider.notifier)
                              .updateBootMessage(message);
                        },
                      );
                    }),
                    RetroButton(
                      label: 'EDIT CUSTOM',
                      onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => BootMessageDialog(
                              initialMessage: settings.bootMessage)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const TerminalSectionHeader(title: 'SPECIMEN_DESIGNATION'),
          Container(
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              border: Border.all(color: palette.foreground, width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'ID: "${activeNickname ?? "NONE"}"',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: palette.foreground,
                    ),
                  ),
                ),
                const RetroButton(
                  label: 'RENAME (PHASE 2)',
                  disabled: true,
                  onPressed: null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RetroButton(
            label: 'REVERT_TO_DEFAULT',
            onPressed: () {
              ref.read(settingsProvider.notifier).revertToDefaults();
            },
          ),
        ],
      ),
    );
  }
}
