import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../state/inventory_notifier.dart';
import '../../shared/terminal_dialog.dart';

class AcquireDialog extends ConsumerWidget {
  const AcquireDialog({super.key, required this.item});
  final KaijuDefinition item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final credits = ref.watch(creditsProvider);
    final balance = credits - item.priceCredits;
    return TerminalDialog(
      title: 'Acquire ${item.displayName}?',
      content: Text(
        balance < 0
            ? 'This kaiju costs ${item.priceCredits} credits. You have $credits and need ${-balance} more.'
            : 'Spend ${item.priceCredits} credits? You’ll have $balance credits left.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      confirmLabel: 'Acquire',
      onConfirm: balance < 0 ? null : () => Navigator.pop(context, true),
    );
  }
}
