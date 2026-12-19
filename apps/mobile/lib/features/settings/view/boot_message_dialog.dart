import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/settings_notifier.dart';
import '../../shared/terminal_dialog.dart';

class BootMessageDialog extends ConsumerStatefulWidget {
  const BootMessageDialog({super.key, required this.initialMessage});
  final String initialMessage;

  @override
  ConsumerState<BootMessageDialog> createState() => _BootMessageDialogState();
}

class _BootMessageDialogState extends ConsumerState<BootMessageDialog> {
  late final controller = TextEditingController(text: widget.initialMessage);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TerminalDialog(
      title: 'Welcome message',
      content: TextField(
        controller: controller,
        maxLength: 60,
        maxLines: 3,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: const InputDecoration(border: OutlineInputBorder()),
        onChanged: (_) => setState(() {}),
      ),
      confirmLabel: 'Save',
      onConfirm:
          controller.text.trim().isEmpty
              ? null
              : () {
                ref
                    .read(settingsProvider.notifier)
                    .updateBootMessage(controller.text);
                Navigator.pop(context);
              },
    );
  }
}
