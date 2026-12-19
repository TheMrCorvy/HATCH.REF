import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/hazard_stripe_decoration.dart';

class TerminalStripe extends StatelessWidget {
  const TerminalStripe({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: HazardStripeDecoration(height: 10),
  );
}

class SpecimenCard extends StatelessWidget {
  const SpecimenCard({
    super.key,
    required this.highlighted,
    required this.child,
  });
  final bool highlighted;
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
          width: highlighted ? 2.2 : 1.2,
        ),
      ),
      child: child,
    );
  }
}
