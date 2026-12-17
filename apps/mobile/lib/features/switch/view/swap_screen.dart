import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/hazard_stripe_decoration.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../core/widgets/system_header_bar.dart';
import '../../../core/widgets/terminal_log_panel.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';

class SwapScreen extends ConsumerWidget {
  final VoidCallback? onDeployedNavigateToRoom;
  final VoidCallback? onOpenEvoMgr;

  const SwapScreen({
    super.key,
    this.onDeployedNavigateToRoom,
    this.onOpenEvoMgr,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameStateProvider);
    final palette = AppPalette.of(context);
    final activeId = gameState.activeKaiju?.id;

    return Column(
      children: [
        SystemHeaderBar(
          leftText: 'SYS: SWAP_MGR // SPECIMEN ROSTER',
          centerText: 'GROUP: SOLO_LOCAL',
          rightText:
              'OWNED: ${gameState.ownedKaijus.length.toString().padLeft(2, '0')}',
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
          child: HazardStripeDecoration(height: 10),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: CameraReticleOverlay(
              child: gameState.ownedKaijus.isEmpty
                  ? Center(
                      child: Text(
                        '> STANDBY ROSTER EMPTY. ACQUIRE SPECIMEN IN [02:SHOP].',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 18,
                          color: palette.foreground,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12.0),
                      itemCount: gameState.ownedKaijus.length,
                      itemBuilder: (context, index) {
                        final kaiju = gameState.ownedKaijus[index];
                        final isActive = kaiju.id == activeId;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10.0),
                          padding: const EdgeInsets.all(10.0),
                          decoration: BoxDecoration(
                            color:
                                isActive ? palette.surface : palette.background,
                            border: Border.all(
                              color: palette.foreground,
                              width: isActive ? 2.2 : 1.2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isActive
                                    ? '* ACTIVE SPECIMEN IN HABITAT'
                                    : 'STANDBY SPECIMEN (0.1X DECAY)',
                                style: TextStyle(
                                  fontFamily: 'VT323',
                                  fontSize: 15,
                                  color: isActive
                                      ? palette.accent
                                      : palette.foreground,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'NAME: ${kaiju.nickname}    TYPE: ${kaiju.kaijuType.toUpperCase()}',
                                style: TextStyle(
                                  fontFamily: 'VT323',
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: palette.foreground,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'SATUR: ${kaiju.hunger}%   ENERGY: ${kaiju.energy}%   JOY: ${kaiju.happiness}%',
                                style: TextStyle(
                                  fontFamily: 'VT323',
                                  fontSize: 16,
                                  color: palette.foreground,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: RetroButton(
                                      label: isActive
                                          ? '* DEPLOYED'
                                          : 'DEPLOY_TO_ROOM',
                                      includePromptArrow: !isActive,
                                      isActive: isActive,
                                      disabled: isActive,
                                      onPressed: () {
                                        ref
                                            .read(settingsProvider.notifier)
                                            .triggerKeystrokeFeedback();
                                        ref
                                            .read(gameStateProvider.notifier)
                                            .switchActiveKaiju(kaiju.id);
                                        if (onDeployedNavigateToRoom != null) {
                                          onDeployedNavigateToRoom!();
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  RetroButton(
                                    label: 'EVO_MGR',
                                    onPressed: onOpenEvoMgr,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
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
        const SystemFooterBar(
          leftLabel: 'MEMORY: 50KB/64KB',
          centerBadge: 'ROSTER_SYNCED',
          rightLabel: 'PID: 8832',
        ),
      ],
    );
  }
}
