import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/theme/app_palette.dart';
import 'package:tamagotchi_mobile/core/theme/app_theme.dart';
import 'package:tamagotchi_mobile/core/widgets/terminal_progress_bar.dart';

void main() {
  for (final (width, scale) in [(120.0, 1.0), (88.0, 1.0), (88.0, 2.0)]) {
    testWidgets('Meter headers fit at width $width and text scale $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTerminalTheme(
            AppPalette.classicKhaki,
            useGoogleFontsNetwork: false,
          ),
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SizedBox(
                width: width * 3,
                child: const Row(
                  children: [
                    Expanded(child: VitalMeterCard(label: 'Energy', value: 8)),
                    Expanded(
                      child: VitalMeterCard(label: 'Fullness', value: 100),
                    ),
                    Expanded(child: VitalMeterCard(label: 'Joy', value: 75)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final cards = find.byType(VitalMeterCard);
      final first = tester.getRect(cards.first);
      for (final (i, label) in ['ENERGY', 'FULLNESS', 'JOY'].indexed) {
        final card = cards.at(i);
        final name = tester.getRect(find.text(label));
        final value = tester.getRect(find.text(['8%', '100%', '75%'][i]));
        final rows = find.descendant(of: card, matching: find.byType(Row));
        final bar = tester.getRect(rows.last);
        expect(tester.getRect(card).height, first.height);
        expect(name.center.dy, closeTo(value.center.dy, 0.01));
        expect(name.left, closeTo(bar.left, 0.01));
        expect(value.right, closeTo(bar.right, 0.01));
        expect(value.left - name.right, greaterThanOrEqualTo(3.99));
        expect(name.bottom, lessThan(bar.top));
        expect(value.bottom, lessThan(bar.top));
      }
    });
  }
}
