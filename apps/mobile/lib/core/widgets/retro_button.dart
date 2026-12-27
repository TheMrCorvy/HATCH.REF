import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

enum RetroButtonStyle { action, navigation, choice }

class RetroButton extends StatelessWidget {
  const RetroButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isActive = false,
    this.isInverted = false,
    this.style = RetroButtonStyle.action,
    this.leadingIcon,
    this.preview,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isActive;
  final bool isInverted;
  final RetroButtonStyle style;
  final IconData? leadingIcon;
  final AppPalette? preview;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final enabled = onPressed != null;
    final inverted = enabled && (isInverted || isActive);
    final ink = enabled ? palette.foreground : palette.disabled;
    final color = inverted ? palette.background : ink;
    final choice = style == RetroButtonStyle.choice;
    // Tight rows and lists can allocate extra width. Keep the ink and hit
    // target local to the label, with a transparent margin for small targets.
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: isActive,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Ink(
                  padding: EdgeInsets.symmetric(
                    horizontal: choice ? 10 : 6,
                    vertical: choice ? 6 : 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                        inverted
                            ? ink
                            : choice
                            ? palette.surface
                            : null,
                    border:
                        choice
                            ? Border(
                              top: BorderSide(color: ink),
                              left: BorderSide(color: ink),
                              right: BorderSide(color: ink),
                              bottom: BorderSide(color: ink, width: 2),
                            )
                            : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _caption(context, color),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _caption(BuildContext context, Color color) {
    final text = label.replaceAll('>', '').trim().toUpperCase();
    final caption = switch (style) {
      RetroButtonStyle.navigation => '[$text]',
      RetroButtonStyle.action => '[ $text ]',
      RetroButtonStyle.choice => text,
    };

    final labelStyle = Theme.of(context).textTheme.labelLarge!.copyWith(
      fontSize: style == RetroButtonStyle.navigation ? 18 : 16,
      color: color,
      letterSpacing: 0.3,
    );

    final spoken = semanticLabel ?? text;
    if (leadingIcon != null) {
      return Semantics(
        label: spoken,
        excludeSemantics: true,
        child: DefaultTextStyle(
          style: labelStyle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('[ '),
              Icon(leadingIcon, size: 18, color: color),
              const SizedBox(width: 4),
              Text(text),
              const Text(' ]'),
            ],
          ),
        ),
      );
    }
    final title = Text(caption, semanticsLabel: spoken, style: labelStyle);
    final sample = preview;
    if (sample == null) return title;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final swatch in [
          sample.foreground,
          sample.background,
          sample.accent,
        ])
          ColoredBox(
            color: swatch,
            child: const SizedBox(width: 7, height: 14),
          ),
        const SizedBox(width: 7),
        title,
      ],
    );
  }
}
