import 'catalog_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../shared/terminal_sections.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../core/widgets/system_header_bar.dart';

import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';

class KaijuStoreScreen extends ConsumerStatefulWidget {
  final VoidCallback? onAcquiredNavigateToRoom;

  const KaijuStoreScreen({
    super.key,
    this.onAcquiredNavigateToRoom,
  });

  @override
  ConsumerState<KaijuStoreScreen> createState() => _KaijuStoreScreenState();
}

class _KaijuStoreScreenState extends ConsumerState<KaijuStoreScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameStateProvider);
    final palette = AppPalette.of(context);
    final selectedDef = kaijuCatalog[_selectedIndex];
    final canAfford = gameState.credits >= selectedDef.priceCredits;

    return Column(
      children: [
        SystemHeaderBar(
          leftText: 'CREDITS: ${gameState.credits} CR',
          centerText: 'STORE // KAIJU_LAB',
          rightText: ownedCountLabel(gameState.ownedKaijus.length),
          highlightLeftValue: true,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: CameraReticleOverlay(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Text(
                      'AVAILABLE SPECIMENS:',
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: palette.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(kaijuCatalog.length, (index) {
                      final item = kaijuCatalog[index];
                      final isSelected = index == _selectedIndex;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: CatalogItemCard(
                            item: item,
                            isSelected: isSelected,
                            onSelect: () {
                              ref
                                  .read(settingsProvider.notifier)
                                  .triggerKeystrokeFeedback();
                              setState(() => _selectedIndex = index);
                            }),
                      );
                    }),
                    const DottedDivider(),
                    Text(
                      '> SELECTION: ${selectedDef.displayName}',
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: palette.foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '> DATA: ${selectedDef.traitsDescription}',
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 15,
                        color: palette.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'PRICE: ${selectedDef.priceCredits} CR       CREDIT_BAL: ${gameState.credits} CR',
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            children: [
              Expanded(
                child: RetroButton(
                  label: 'ACQUIRE',
                  isInverted: true,
                  disabled: !canAfford,
                  onPressed: () {
                    ref
                        .read(settingsProvider.notifier)
                        .triggerKeystrokeFeedback();
                    final bought =
                        ref.read(gameStateProvider.notifier).buyKaiju(
                              kaijuType: selectedDef.kaijuType,
                              price: selectedDef.priceCredits,
                            );
                    if (bought) widget.onAcquiredNavigateToRoom?.call();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        LoggedFooter(
            logs: gameState.terminalLogs,
            footer: const SystemFooterBar(
              leftLabel: 'NETWORK: OFFLINE_POC',
              centerBadge: 'MARKET_ENCRYPTED',
              rightLabel: 'PID: 9901',
            )),
      ],
    );
  }
}
