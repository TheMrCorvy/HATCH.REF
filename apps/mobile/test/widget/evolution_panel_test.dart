import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/features/evolution/view/evolution_panel.dart';

void main() {
  testWidgets('Growth phases wrap in a narrow panel and retain their order',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: SizedBox(
                width: 200,
                child: EvolutionPanel(
                    title: 'Timeline', child: GrowthTimeline())))));
    expect(tester.takeException(), isNull);
    expect(find.text('CHILD'), findsOneWidget);
    expect(tester.getTopLeft(find.text('ELDER')).dy,
        greaterThan(tester.getTopLeft(find.text('BABY')).dy));
  });
}
