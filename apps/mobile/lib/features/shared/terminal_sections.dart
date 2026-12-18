import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/hazard_stripe_decoration.dart';
import '../../core/widgets/system_header_bar.dart';
import '../../core/widgets/terminal_log_panel.dart';

String ownedCountLabel(int count) =>
    "OWNED: ${count.toString().padLeft(2, '0')}";

class TerminalStripe extends StatelessWidget {
  const TerminalStripe({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: HazardStripeDecoration(height: 10));
}

class LoggedFooter extends StatelessWidget {
  const LoggedFooter(
      {super.key, required this.logs, this.footer = const SystemFooterBar()});
  final List<String> logs;
  final SystemFooterBar footer;
  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TerminalLogPanel(logs: logs)),
        const TerminalStripe(),
        footer
      ]);
}

class SpecimenCard extends StatelessWidget {
  const SpecimenCard(
      {super.key,
      required this.highlighted,
      required this.child,
      this.highlightWidth = 2.2});
  final bool highlighted;
  final double highlightWidth;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: highlighted ? palette.surface : palette.background,
            border: Border.all(
                color: palette.foreground,
                width: highlighted ? highlightWidth : 1.2)),
        child: child);
  }
}
