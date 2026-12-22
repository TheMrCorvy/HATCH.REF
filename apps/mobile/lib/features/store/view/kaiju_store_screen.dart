import '../../../models/identifiers.dart';
import '../../../models/purchase.dart';
import '../../../state/adoption.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';
import 'acquire_dialog.dart';
import 'catalog_item_card.dart';

class KaijuStoreScreen extends ConsumerStatefulWidget {
  const KaijuStoreScreen({super.key, this.onAcquiredNavigateToRoom});
  final VoidCallback? onAcquiredNavigateToRoom;

  @override
  ConsumerState<KaijuStoreScreen> createState() => _KaijuStoreScreenState();
}

class _KaijuStoreScreenState extends ConsumerState<KaijuStoreScreen> {
  KaijuDefinition? _selected;

  void _select(KaijuDefinition item) {
    ref.read(settingsProvider.notifier).triggerKeystrokeFeedback();
    setState(() => _selected = item);
  }

  Future<void> _confirm(KaijuDefinition item) async {
    _select(item);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AcquireDialog(item: item),
    );
    if (!mounted || confirmed != true) return;
    ref.read(settingsProvider.notifier).triggerKeystrokeFeedback();
    final bought = ref
        .read(gameStateProvider.notifier)
        .buyKaiju(CatalogItemId(item.itemId));
    switch (bought) {
      case Purchased():
        widget.onAcquiredNavigateToRoom?.call();
      case InsufficientFunds() || UnknownItem():
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: CameraReticleOverlay(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Text('Choose a kaiju', style: theme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Tap a kaiju for details or its price to buy.',
              style: theme.bodySmall,
            ),
            for (final item in ref.watch(catalogProvider))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: CatalogItemCard(
                  item: item,
                  isSelected: item == _selected,
                  onSelect: () => _select(item),
                  onPrice: () => _confirm(item),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
