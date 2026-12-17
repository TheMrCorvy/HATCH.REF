import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/hazard_stripe_decoration.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../core/widgets/system_header_bar.dart';
import '../../../core/widgets/terminal_log_panel.dart';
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
          rightText:
              'OWNED: ${gameState.ownedKaijus.length.toString().padLeft(2, '0')}',
          highlightLeftValue: true,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: CameraReticleOverlay(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                        child: GestureDetector(
                          onTap: () {
                            ref
                                .read(settingsProvider.notifier)
                                .triggerKeystrokeFeedback();
                            setState(() {
                              _selectedIndex = index;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? palette.surface
                                  : palette.background,
                              border: Border.all(
                                color: palette.foreground,
                                width: isSelected ? 2.5 : 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ID: ${item.itemId.toUpperCase()}  "${item.displayName}"',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'VT323',
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                          color: palette.foreground,
                                        ),
                                      ),
                                      Text(
                                        'STATUS: AVAILABLE // AUTO-DESIGNATION',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'VT323',
                                          fontSize: 14,
                                          color: palette.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                    vertical: 4.0,
                                  ),
                                  color: palette.foreground,
                                  child: Text(
                                    'CR: ${item.priceCredits}',
                                    style: TextStyle(
                                      fontFamily: 'VT323',
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: palette.background,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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
                    const Spacer(),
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
                    if (bought && widget.onAcquiredNavigateToRoom != null) {
                      widget.onAcquiredNavigateToRoom!();
                    }
                  },
                ),
              ),
            ],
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
          leftLabel: 'NETWORK: OFFLINE_POC',
          centerBadge: 'MARKET_ENCRYPTED',
          rightLabel: 'PID: 9901',
        ),
      ],
    );
  }
}
