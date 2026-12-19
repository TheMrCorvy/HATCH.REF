import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/features/evolution/view/evolution_panel.dart';
import 'package:tamagotchi_mobile/features/evolution/view/joy_chart.dart';
import 'package:tamagotchi_mobile/models/age_phase.dart';

void main() {
  testWidgets('All five stages and all seven days align in a narrow panel', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 240,
            child: EvolutionPanel(
              title: 'Timeline',
              child: Column(
                children: [GrowthTimeline(phase: AgePhase.child), JoyChart()],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final stages = find.descendant(
      of: find.byType(GrowthTimeline),
      matching: find.byType(Expanded),
    );
    expect(stages, findsNWidgets(5));
    final first = tester.getRect(stages.first);
    for (var i = 1; i < 5; i++) {
      final rect = tester.getRect(stages.at(i));
      expect(rect.width, closeTo(first.width, 0.01));
      expect(rect.top, first.top);
      expect(rect.left, greaterThan(first.left));
    }
    expect(find.text('Child'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Mon')).dy,
      tester.getCenter(find.text('Sun')).dy,
    );
    final bars = find.descendant(
      of: find.byType(JoyChart),
      matching: find.byType(FractionallySizedBox),
    );
    expect(bars, findsNWidgets(7));
    final firstBar = tester.widget<FractionallySizedBox>(bars.first);
    expect(firstBar.heightFactor, 0.5);
    expect(
      tester.getCenter(find.text('50%')).dx,
      closeTo(tester.getCenter(find.text('Mon')).dx, 0.01),
    );
  });
}
