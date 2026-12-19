import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/widgets/camera_reticle_overlay.dart';
import 'package:tamagotchi_mobile/core/widgets/terminal_log_panel.dart';
import 'package:tamagotchi_mobile/core/theme/app_palette.dart';
import 'package:tamagotchi_mobile/core/theme/app_theme.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_bottom_nav.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_button.dart';
import 'package:tamagotchi_mobile/core/widgets/terminal_progress_bar.dart';

void main() {
  group('Terminal Component Library Widget Tests', () {
    testWidgets('Log strips built-in prompts and preserves sentence case', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TerminalLogPanel(
              logs: ['> Welcome back.', '> > Time to play!', 'Good night.'],
            ),
          ),
        ),
      );
      expect(find.text('> Welcome back.'), findsOneWidget);
      expect(find.text('Time to play!'), findsOneWidget);
      expect(find.text('Good night.'), findsOneWidget);
      expect(find.textContaining('>'), findsOneWidget);
    });

    testWidgets('Full history follows repeated actions after scrolling up', (
      tester,
    ) async {
      final logs = List.generate(25, (i) => 'Event $i');
      Future<void> show(List<String> history) => tester.pumpWidget(
        MaterialApp(home: Scaffold(body: TerminalLogPanel(logs: history))),
      );
      await show(logs);
      expect(find.text('Event 24').hitTestable(), findsOneWidget);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 240),
      );
      await tester.pumpAndSettle();
      expect(find.text('Event 24').hitTestable(), findsNothing);
      await show([...logs.skip(1), 'Event 24']);
      expect(find.text('Event 24').hitTestable(), findsNWidgets(2));
    });

    testWidgets('Frame reserves the corner gutter outside scrolling content', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 180,
              child: CameraReticleOverlay(
                child: ListView(children: const [SizedBox(height: 500)]),
              ),
            ),
          ),
        ),
      );
      final frame = tester.getRect(find.byType(CameraReticleOverlay));
      final list = tester.getRect(find.byType(ListView));
      expect(list, frame.deflate(18));
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      expect(tester.getRect(find.byType(ListView)), list);
    });

    testWidgets('RetroButton renders bracket prompt and triggers callback', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTerminalTheme(
            AppPalette.classicKhaki,
            useGoogleFontsNetwork: false,
          ),
          home: Scaffold(
            body: RetroButton(label: '> eat', onPressed: () => tapped = true),
          ),
        ),
      );

      expect(find.text('[ EAT ]'), findsOneWidget);
      await tester.tap(find.text('[ EAT ]'));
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
      },
    );

    testWidgets(
      'A wide parent keeps the label compact and the hit area usable',
      (tester) async {
        var pressed = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RetroButton(label: '-', onPressed: () => pressed = true),
                  RetroButton(
                    label: 'Options',
                    style: RetroButtonStyle.choice,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        final faces = find.byType(Ink);
        final target = tester.getRect(find.byType(InkWell).first);
        expect(target.height, greaterThanOrEqualTo(44));
        expect(target.width, greaterThanOrEqualTo(44));
        expect(target.width, lessThan(150));
        expect(tester.getSize(faces.first).height, lessThan(target.height));
        expect(tester.getSize(faces.last).width, lessThan(200));
        await tester.tapAt(Offset(target.center.dx, target.top + 2));
        expect(pressed, isTrue);
      },
    );

    testWidgets('RetroBottomNav renders all 4 PoC tabs and reports selection', (
      tester,
    ) async {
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

      expect(find.text('[ROOM]'), findsOneWidget);
      expect(find.text('[SHOP]'), findsOneWidget);
      expect(find.text('[SWAP]'), findsOneWidget);
      expect(find.text('[CONF]'), findsOneWidget);

      final nav = find.byType(RetroBottomNav);
      final buttons = find.descendant(of: nav, matching: find.byType(Ink));
      expect(buttons, findsNWidgets(4));
      for (final button in tester.widgetList<Ink>(buttons)) {
        final face = button.decoration! as BoxDecoration;
        expect(face.border, isNull);
        expect(
          face.color,
          button == tester.widget<Ink>(buttons.first)
              ? AppPalette.classicKhaki.foreground
              : isNull,
        );
      }
      final row = tester.getRect(nav);
      for (var i = 0; i < 4; i++) {
        final rect = tester.getRect(buttons.at(i));
        expect(rect.height, lessThan(row.height));
        expect(row.contains(rect.center), isTrue);
        expect(rect.center.dy, closeTo(row.center.dy, 1));
      }

      await tester.tap(find.text('[SWAP]'));
      expect(selectedTab, AppTab.swap);
    });
  });
}
