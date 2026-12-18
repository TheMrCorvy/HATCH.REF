import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../state/settings_notifier.dart';
import 'step_control.dart';

class SystemControls extends ConsumerWidget {
  final VoidCallback onOpenEvoMgr;
  const SystemControls({super.key, required this.onOpenEvoMgr});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final palette = AppPalette.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TerminalSectionHeader(title: 'SYSTEM_CONTROLS'),
          StepControl(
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
          StepControl(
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
          StepControl(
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
                  _hardwareRow(palette, 'OS', 'UNIX_TAMAGOTCHI V.1.0.4'),
                  const DottedDivider(height: 10),
                  _hardwareRow(palette, 'RENDER', 'FLAME_ENGINE / BAYER_4X4'),
                  const DottedDivider(height: 10),
                  _hardwareRow(palette, 'PALETTE', palette.displayName),
                  const DottedDivider(height: 10),
                  _hardwareRow(
                      palette, 'SYNC_STATUS', 'MULTIPLAYER_OFFLINE (POC)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          RetroButton(
            label: 'EVO_MGR // GROWTH_TIMELINE',
            isInverted: true,
            onPressed: onOpenEvoMgr,
          ),
        ],
      ),
    );
  }

  Widget _hardwareRow(AppPalette palette, String key, String value) {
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
        Flexible(
            child: Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.accent,
          ),
        )),
      ],
    );
  }
}
