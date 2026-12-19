import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/retro_button.dart';

class TerminalDialog extends StatelessWidget {
  const TerminalDialog({
    super.key,
    required this.title,
    required this.content,
    required this.confirmLabel,
    required this.onConfirm,
  });

  final String title;
  final Widget content;
  final String confirmLabel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: palette.background,
      shape: Border.all(color: palette.foreground, width: 2),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      content: content,
      actionsOverflowButtonSpacing: 6,
      actions: [
        RetroButton(label: 'Cancel', onPressed: () => Navigator.pop(context)),
        RetroButton(
          label: confirmLabel,
          isInverted: true,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
