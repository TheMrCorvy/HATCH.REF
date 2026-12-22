import '../../../models/care_outcome.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../models/kaiju_state.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';
import 'roster_card.dart';

class SwapScreen extends ConsumerWidget {
  const SwapScreen({
    super.key,
    required this.onDeployedNavigateToRoom,
    required this.onViewGrowth,
  });

  final VoidCallback onDeployedNavigateToRoom;
  final ValueChanged<KaijuInstance> onViewGrowth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameStateProvider);
    final roster = game.ownedKaijus;
    final activeId = game.activeKaiju?.id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: CameraReticleOverlay(
        child:
            roster.isEmpty
                ? const Center(
                  child: Text(
                    'Visit the shop to get your first kaiju.',
                    textAlign: TextAlign.center,
                  ),
                )
                : ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: roster.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final kaiju = roster[index];
                    return RosterCard(
                      kaiju: kaiju,
                      isActive: kaiju.id == activeId,
                      onViewGrowth: () => onViewGrowth(kaiju),
                      onDeploy: () {
                        ref
                            .read(settingsProvider.notifier)
                            .triggerKeystrokeFeedback();
                        final result = ref
                            .read(gameStateProvider.notifier)
                            .switchActiveKaiju(kaiju.id);
                        switch (result) {
                          case SwitchResult.selected:
                            onDeployedNavigateToRoom();
                          case SwitchResult.notOwned:
                            return;
                        }
                      },
                    );
                  },
                ),
      ),
    );
  }
}
