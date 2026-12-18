import 'roster_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../shared/terminal_sections.dart';
import '../../../core/widgets/system_header_bar.dart';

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
          rightText: ownedCountLabel(gameState.ownedKaijus.length),
        ),
        const TerminalStripe(),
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

                        return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RosterCard(
                                kaiju: kaiju,
                                isActive: isActive,
                                onOpenEvoMgr: onOpenEvoMgr,
                                onDeploy: () {
                                  ref
                                      .read(settingsProvider.notifier)
                                      .triggerKeystrokeFeedback();
                                  ref
                                      .read(gameStateProvider.notifier)
                                      .switchActiveKaiju(kaiju.id);
                                  onDeployedNavigateToRoom?.call();
                                }));
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        LoggedFooter(
            logs: gameState.terminalLogs,
            footer: const SystemFooterBar(
              leftLabel: 'MEMORY: 50KB/64KB',
              centerBadge: 'ROSTER_SYNCED',
              rightLabel: 'PID: 8832',
            )),
      ],
    );
  }
}
