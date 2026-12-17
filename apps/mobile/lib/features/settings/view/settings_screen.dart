import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/hazard_stripe_decoration.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../core/widgets/system_header_bar.dart';
import '../../../core/widgets/terminal_sub_tab_bar.dart';
import '../../../plugins/executors/generic_customization_renderer.dart';
import '../../../plugins/models/customization_plugin_config.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/settings_notifier.dart';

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
  int _selectedSubTab = 0; // 0 = SYS_DIAG, 1 = CUSTOMIZE

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final activeKaiju = ref.watch(activeKaijuProvider);
    final palette = AppPalette.of(context);

    return Column(
      children: [
        SystemHeaderBar(
          leftText: 'SYS_DIAG: CONFIG_01',
          centerText: 'ROOT // ${activeKaiju?.nickname ?? "TITAN-01"}',
          rightText: '${settings.refreshRateHz}HZ',
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
          child: HazardStripeDecoration(height: 10),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: TerminalSubTabBar(
            tabs: const ['SYS_DIAG', 'CUSTOMIZE'],
            selectedIndex: _selectedSubTab,
            onTabSelected: (idx) {
              ref.read(settingsProvider.notifier).triggerKeystrokeFeedback();
              setState(() {
                _selectedSubTab = idx;
              });
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _selectedSubTab == 0
                ? _buildSysDiagTab(context, settings, palette)
                : _buildCustomizeTab(
                    context, settings, palette, activeKaiju?.nickname),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
          child: HazardStripeDecoration(height: 10),
        ),
        const SystemFooterBar(
          leftLabel: 'HW_ID: 0X4F92-BETA',
          centerBadge: 'DIAG_MODE_ACTIVE',
          rightLabel: 'SESS_T: 824S',
        ),
      ],
    );
  }

  Widget _buildSysDiagTab(
    BuildContext context,
    SettingsState settings,
    AppPalette palette,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TerminalSectionHeader(title: 'SYSTEM_CONTROLS'),
          _buildStepControlRow(
            context: context,
            label: 'AUDIO_GAIN',
            valueText: settings.isMuted ? 'MUTED' : '${settings.audioGain}%',
            leftButton: '-',
            rightButton: '+',
            onLeft: () => ref
                .read(settingsProvider.notifier)
                .setAudioGain(settings.audioGain - 15),
            onRight: () => ref
                .read(settingsProvider.notifier)
                .setAudioGain(settings.audioGain + 15),
            fraction: settings.isMuted ? 0.0 : settings.audioGain / 100.0,
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: RetroButton(
              label: settings.isMuted ? 'UNMUTE' : 'MUTE',
              isActive: settings.isMuted,
              onPressed: () {
                ref.read(settingsProvider.notifier).toggleMute();
              },
            ),
          ),
          const SizedBox(height: 6),
          _buildStepControlRow(
            context: context,
            label: 'OS_LUMINANCE (SHADER THRESHOLD)',
            valueText: '${settings.osLuminance}%',
            leftButton: '*',
            rightButton: '#',
            onLeft: () => ref
                .read(settingsProvider.notifier)
                .setOsLuminance(settings.osLuminance - 10),
            onRight: () => ref
                .read(settingsProvider.notifier)
                .setOsLuminance(settings.osLuminance + 10),
            fraction: settings.osLuminance / 100.0,
          ),
          const SizedBox(height: 6),
          _buildStepControlRow(
            context: context,
            label: 'REFRESH_RATE (HZ SIMULATION)',
            valueText: '${settings.refreshRateHz} HZ',
            leftButton: 'S',
            rightButton: 'F',
            onLeft: () => ref
                .read(settingsProvider.notifier)
                .cycleRefreshRate(faster: false),
            onRight: () => ref
                .read(settingsProvider.notifier)
                .cycleRefreshRate(faster: true),
            fraction: settings.refreshRateHz / 60.0,
          ),
          const SizedBox(height: 10),
          const TerminalSectionHeader(title: 'HARDWARE_INFO'),
          CameraReticleOverlay(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  _hwRow(palette, 'OS', 'UNIX_TAMAGOTCHI V.1.0.4'),
                  const DottedDivider(height: 10),
                  _hwRow(palette, 'RENDER', 'FLAME_ENGINE / BAYER_4X4'),
                  const DottedDivider(height: 10),
                  _hwRow(palette, 'PALETTE', palette.displayName),
                  const DottedDivider(height: 10),
                  _hwRow(palette, 'SYNC_STATUS', 'MULTIPLAYER_OFFLINE (POC)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          RetroButton(
            label: 'EVO_MGR // GROWTH_TIMELINE',
            isInverted: true,
            onPressed: widget.onOpenEvoMgr,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizeTab(
    BuildContext context,
    SettingsState settings,
    AppPalette palette,
    String? activeNickname,
  ) {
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
                      final msg =
                          GenericCustomizationRenderer.resolveBootMessage(
                              preset);
                      return RetroButton(
                        label: preset.displayName,
                        isActive: settings.bootMessage == msg,
                        onPressed: () {
                          ref
                              .read(settingsProvider.notifier)
                              .updateBootMessage(msg);
                        },
                      );
                    }),
                    RetroButton(
                      label: 'EDIT CUSTOM',
                      onPressed: () =>
                          _showBootMessageDialog(context, settings.bootMessage),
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

  Future<void> _showBootMessageDialog(
    BuildContext context,
    String currentMsg,
  ) async {
    final controller = TextEditingController(text: currentMsg);
    final palette = AppPalette.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: palette.background,
          shape: Border.all(color: palette.foreground, width: 2.0),
          title: Text(
            'CONFIGURE_BOOT_SEQUENCE',
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 20,
              color: palette.foreground,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLength: 60,
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 18,
              color: palette.foreground,
            ),
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: palette.foreground),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: palette.accent, width: 2.0),
              ),
            ),
          ),
          actions: [
            RetroButton(
              label: 'CANCEL',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            RetroButton(
              label: 'APPLY',
              isInverted: true,
              onPressed: () {
                ref
                    .read(settingsProvider.notifier)
                    .updateBootMessage(controller.text);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildStepControlRow({
    required BuildContext context,
    required String label,
    required String valueText,
    required String leftButton,
    required String rightButton,
    required VoidCallback onLeft,
    required VoidCallback onRight,
    required double fraction,
  }) {
    final palette = AppPalette.of(context);
    final clamped = fraction.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 16,
                  color: palette.foreground,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueText,
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: palette.foreground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            GestureDetector(
              onTap: onLeft,
              child: Text(
                '[ $leftButton ]',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: palette.foreground,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final thumbX = (constraints.maxWidth - 14.0) * clamped;
                  return SizedBox(
                    height: 22,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: palette.foreground,
                              width: 1.2,
                            ),
                          ),
                        ),
                        Positioned(
                          left: thumbX,
                          child: Container(
                            width: 14,
                            height: 20,
                            color: palette.foreground,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onRight,
              child: Text(
                '[ $rightButton ]',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: palette.foreground,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _hwRow(AppPalette palette, String key, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            key,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 16,
              color: palette.foreground,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.accent,
          ),
        ),
      ],
    );
  }
}
