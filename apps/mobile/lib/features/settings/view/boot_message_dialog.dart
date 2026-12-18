import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../state/settings_notifier.dart';

class BootMessageDialog extends ConsumerStatefulWidget {
  final String initialMessage;
  const BootMessageDialog({super.key, required this.initialMessage});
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
    final palette = AppPalette.of(context);
    return AlertDialog(
      backgroundColor: palette.background,
      shape: Border.all(color: palette.foreground, width: 2.0),
      title: Text(
        'CONFIGURE_BOOT_SEQUENCE',
        style: TextStyle(
          fontFamily: 'VT323',
          fontSize: 20,
          color: palette.foreground,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: TextField(
        controller: controller,
        maxLength: 60,
        style: TextStyle(
          fontFamily: 'VT323',
          fontSize: 18,
          color: palette.foreground,
        ),
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: palette.foreground),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: palette.accent, width: 2.0),
          ),
        ),
      ),
      actions: [
        RetroButton(
          label: 'CANCEL',
          onPressed: () => Navigator.of(context).pop(),
        ),
        RetroButton(
          label: 'APPLY',
          isInverted: true,
          onPressed: () {
            ref
                .read(settingsProvider.notifier)
                .updateBootMessage(controller.text);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
