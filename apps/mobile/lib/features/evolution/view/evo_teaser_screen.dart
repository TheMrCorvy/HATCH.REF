import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../../core/widgets/hazard_stripe_decoration.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../core/widgets/system_header_bar.dart';
import '../../../state/inventory_notifier.dart';

class EvoTeaserScreen extends ConsumerWidget {
  final VoidCallback onReturn;

  const EvoTeaserScreen({
    super.key,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeKaiju = ref.watch(activeKaijuProvider);
    final palette = AppPalette.of(context);
    final designation = activeKaiju?.nickname ?? 'TITAN-01';

    final phases = [
      ('PHASE:01', 'BABY'),
      ('PHASE:02', 'CHILD'),
      ('PHASE:03', 'YOUNG'),
      ('PHASE:04', 'ADULT'),
      ('PHASE:05', 'ELDER'),
    ];

    return Column(
      children: [
        SystemHeaderBar(
          leftText: 'SUB_SYS: $designation',
          centerText: 'EVO_MGR // V.2.1',
          rightText: 'STATIC_PREVIEW',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.foreground, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'HISTORICAL_EVOLUTION',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                      color: palette.foreground,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.foreground, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GROWTH_TIMELINE (PHASE 3 TEASER)',
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: palette.accent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(phases.length, (i) {
                          final isCurrent = i == 1; // PoC static phase = CHILD
                          return Column(
                            children: [
                              Text(
                                '[${phases[i].$1}]',
                                style: TextStyle(
                                  fontFamily: 'VT323',
                                  fontSize: 13,
                                  color: isCurrent
                                      ? palette.accent
                                      : palette.foreground,
                                  fontWeight: isCurrent
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              Text(
                                phases[i].$2,
                                style: TextStyle(
                                  fontFamily: 'VT323',
                                  fontSize: 15,
                                  color: isCurrent
                                      ? palette.accent
                                      : palette.foreground,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.foreground, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'METRIC_VARIANCE [7D]',
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: palette.accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'MAX 100% |        .---.\n'
                        '         |   .---/     \\---.\n'
                        'MIN   0% +-------------------\n'
                        '           M  T  W  T  F  S  S\n'
                        '            [UNIT: JOY_INDEX]',
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 15,
                          height: 1.15,
                          color: palette.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.foreground, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ARCHIVED_METRICS',
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: palette.accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _metricRow(context, 'PEAK_ENERGY_LVL', '0X64 [100%]'),
                      const DottedDivider(height: 8),
                      _metricRow(
                          context, 'FEED_RATE', 'OPTIMAL (HUMAN CLUSTERS)'),
                      const DottedDivider(height: 8),
                      _metricRow(context, 'RAMPAGE_EVENTS', '000_POC_OFFLINE'),
                      const DottedDivider(height: 8),
                      _metricRow(context, 'DNA_INTEGRITY', '99.8% STABLE'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
          child: Row(
            children: [
              Expanded(
                child: RetroButton(
                  label: 'RETURN',
                  includePromptArrow: false,
                  onPressed: onReturn,
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: HazardStripeDecoration(height: 10),
        ),
        const SystemFooterBar(
          leftLabel: 'STORAGE: 52KB/64KB',
          centerBadge: 'SECURE_DATA',
          rightLabel: 'PID: 8832',
        ),
      ],
    );
  }

  Widget _metricRow(BuildContext context, String key, String value) {
    final palette = AppPalette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          key,
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: 16,
            color: palette.foreground,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.foreground,
          ),
        ),
      ],
    );
  }
}
