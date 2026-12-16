import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dither_engine/dithered_viewport.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/hazard_stripe_decoration.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../core/widgets/system_header_bar.dart';
import '../../../core/widgets/terminal_log_panel.dart';
import '../../../core/widgets/terminal_progress_bar.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';
import '../widgets/action_button_bar.dart';

class RoomScreen extends ConsumerWidget {
  final VoidCallback? onOpenShopRequested;

  const RoomScreen({
    super.key,
    this.onOpenShopRequested,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kaiju = ref.watch(activeKaijuProvider);
    final gameState = ref.watch(gameStateProvider);
    final settings = ref.watch(settingsProvider);
    final palette = AppPalette.of(context);

    if (kaiju == null) {
      return Column(
        children: [
          SystemHeaderBar(
            leftText: 'SUB_SYS: UNASSIGNED',
            centerText: 'HABITAT // IDLE',
            rightText: 'CR: ${gameState.credits}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
            child: HazardStripeDecoration(height: 10),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: CameraReticleOverlay(
                topLeftLine1: '[LOC: CH-04]',
                topLeftLine2: '[STATUS: VACANT]',
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '> NO ACTIVE KAIJU DETECTED IN HABITAT.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 20,
                            color: palette.foreground,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        RetroButton(
                          label: 'ACCESS KAIJU_LAB (02:SHOP)',
                          isInverted: true,
                          onPressed: onOpenShopRequested,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TerminalLogPanel(logs: gameState.terminalLogs),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
            child: HazardStripeDecoration(height: 10),
          ),
          const SystemFooterBar(),
        ],
      );
    }

    final kaijuDef = getKaijuDefinition(kaiju.kaijuType);

    return Column(
      children: [
        SystemHeaderBar(
          leftText: 'SUB_SYS: ${kaiju.nickname}',
          centerText: '0X4F92 // 1.0.4-BETA',
          rightText: 'CR: ${gameState.credits}',
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
          child: HazardStripeDecoration(height: 10),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            children: [
              Expanded(
                child: VitalMeterCard(
                  label: 'VITALS.ENERGY',
                  value: kaiju.energy,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: VitalMeterCard(
                  label: 'VITALS.SATUR',
                  value: kaiju.hunger,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: VitalMeterCard(
                  label: 'VITALS.JOY',
                  value: kaiju.happiness,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: CameraReticleOverlay(
              topLeftLine1: '[LOC: CH-04]',
              topLeftLine2: '[FRM: ${settings.refreshRateHz}HZ]',
              bottomRightLine1: 'TYPE: ${kaiju.kaijuType.toUpperCase()}',
              bottomRightLine2:
                  'STAT: ${kaiju.currentActionState.toUpperCase()}_ID_004',
              child: DitheredViewport(
                kaijuDef: kaijuDef,
                action: kaiju.currentActionState,
                luminanceBias: settings.shaderLuminanceBias,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.0),
          child: DynamicActionButtonBar(),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: TerminalLogPanel(logs: gameState.terminalLogs),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
          child: HazardStripeDecoration(height: 10),
        ),
        const SystemFooterBar(),
      ],
    );
  }
}
