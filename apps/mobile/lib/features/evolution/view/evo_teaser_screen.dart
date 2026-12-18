import 'evolution_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/dotted_divider.dart';
import '../../shared/terminal_sections.dart';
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
                const EvolutionPanel(
                    title: 'GROWTH_TIMELINE (PHASE 3 TEASER)',
                    child: GrowthTimeline()),
                const SizedBox(height: 10),
                EvolutionPanel(
                    title: 'METRIC_VARIANCE [7D]',
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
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
                    )),
                const SizedBox(height: 10),
                EvolutionPanel(
                  title: 'ARCHIVED_METRICS',
                  child: Column(
                    children: [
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
        const TerminalStripe(),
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
    return SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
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
        ));
  }
}
