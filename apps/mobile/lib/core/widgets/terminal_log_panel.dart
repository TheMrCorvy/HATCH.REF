import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class TerminalLogPanel extends StatelessWidget {
  const TerminalLogPanel({super.key, required this.logs});
  final List<String> logs;

  // Old saves and plugin messages can already contain terminal prompts.
  static final _prefix = RegExp(r'^[ \t>]+', multiLine: true);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final style = Theme.of(context).textTheme.bodySmall!;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * 1.2;
    return Container(
      height: lineHeight * 3 + 16,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border.all(color: palette.foreground, width: 1.2),
      ),
      child: SingleChildScrollView(
        key: ObjectKey(logs),
        primary: false,
        reverse: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, line) in logs.indexed)
              _entry(line, index, style.copyWith(height: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _entry(String line, int index, TextStyle style) {
    final label = Text(
      "${index == 0 ? '> ' : ''}${line.replaceAll(_prefix, '')}",
      style: style,
    );
    if (index != logs.length - 1) return label;
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 220),
      tween: Tween(begin: 0.45, end: 1.0),
      builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
      child: label,
    );
  }
}
