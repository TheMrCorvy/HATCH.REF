import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/theme/app_palette.dart';
import 'package:tamagotchi_mobile/core/theme/app_theme.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_bottom_nav.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_button.dart';
import 'package:tamagotchi_mobile/core/widgets/terminal_progress_bar.dart';

void main() {
  group('Terminal Component Library Widget Tests', () {
    testWidgets('RetroButton renders bracket prompt and triggers callback',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTerminalTheme(
            AppPalette.classicKhaki,
            useGoogleFontsNetwork: false,
          ),
          home: Scaffold(
            body: RetroButton(
              label: 'eat',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('[ > EAT ]'), findsOneWidget);
      await tester.tap(find.text('[ > EAT ]'));
      expect(tapped, isTrue);
    });

    testWidgets(
        'TerminalProgressBar and VitalMeterCard clamp and display percentage',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTerminalTheme(
            AppPalette.amberMonitor,
            useGoogleFontsNetwork: false,
          ),
          home: const Scaffold(
            body: Column(
              children: [
                TerminalProgressBar(label: 'VITALS.SATUR', value: 80),
                VitalMeterCard(label: 'VITALS.ENERGY', value: 60),
              ],
            ),
          ),
        ),
      );

      expect(find.textContaining('80%'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
    });

    testWidgets('RetroBottomNav renders all 4 PoC tabs and reports selection',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var selectedTab = AppTab.room;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTerminalTheme(
            AppPalette.classicKhaki,
            useGoogleFontsNetwork: false,
          ),
          home: Scaffold(
            bottomNavigationBar: RetroBottomNav(
              currentTab: selectedTab,
              onTabChanged: (tab) => selectedTab = tab,
            ),
          ),
        ),
      );

      expect(find.text('[01:ROOM]'), findsOneWidget);
      expect(find.text('[02:SHOP]'), findsOneWidget);
      expect(find.text('[03:SWAP]'), findsOneWidget);
      expect(find.text('[04:CONF]'), findsOneWidget);

      await tester.tap(find.text('[03:SWAP]'));
      expect(selectedTab, AppTab.swap);
    });
  });
}
