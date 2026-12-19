import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../state/settings_notifier.dart';
import '../../shared/stat_row.dart';
import '../../room/logic/room_clock.dart';
import 'step_control.dart';

class SystemControls extends ConsumerWidget {
  const SystemControls({super.key, required this.onViewGrowth});
  final VoidCallback? onViewGrowth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controls = ref.read(settingsProvider.notifier);
    final sound = settings.isMuted ? 0 : settings.audioGain;
    final clock = ref.watch(roomClockProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepControl(
          label: 'Button sound',
          valueText: sound == 0 ? 'Off' : '$sound%',
          hint:
              'Set to zero to turn clicks off. Your phone controls the volume.',
          decrease: () => controls.setAudioGain(sound - 15),
          increase: () => controls.setAudioGain(sound + 15),
          fraction: sound / 100,
        ),
        StepControl(
          label: 'Room time',
          valueText: '${clock.label} (${clock.percent}%)',
          hint:
              'The room clock runs in real time. 0% is midnight and 100% is 23:59.',
          decrease: () => controls.setRoomTime(clock.previousStep),
          increase: () => controls.setRoomTime(clock.nextStep),
          fraction: clock.percent / 100,
        ),
        const TerminalSectionHeader(title: 'Game info'),
        CameraReticleOverlay(
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.bodySmall!,
            child: Column(
              children: [
                const StatRow('Version', '1.0.4'),
                const DottedDivider(),
                const StatRow('Graphics', '1-bit pixel art'),
                const DottedDivider(),
                StatRow('Theme', AppPalette.of(context).displayName),
                const DottedDivider(),
                const StatRow('Play mode', 'Offline'),
              ],
            ),
          ),
        ),
        if (onViewGrowth != null) ...[
          const SizedBox(height: 12),
          RetroButton(
            label: 'View growth',
            isInverted: true,
            onPressed: onViewGrowth,
          ),
        ],
      ],
    );
  }
}
