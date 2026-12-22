import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/features/room/logic/room_clock.dart';
import 'package:tamagotchi_mobile/features/settings/view/customization_panel.dart';
import 'package:tamagotchi_mobile/features/settings/view/settings_screen.dart';
import 'package:tamagotchi_mobile/features/settings/view/system_controls.dart';
import 'package:tamagotchi_mobile/state/inventory_notifier.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';

void main() {
  testWidgets('Settings supports small phones and keeps mixed-case greetings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final snapshot = await PluginRegistry().loadBundledPocManifest();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pluginRegistryProvider.overrideWithValue(snapshot),
          activeKaijuProvider.overrideWithValue(null),
        ],
        child: MaterialApp(
          home: Scaffold(body: SettingsScreen(onViewGrowth: (_) {})),
        ),
      ),
    );
    expect(find.byType(SystemControls), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
      listen: false,
    );
    expect(find.textContaining('MUTE'), findsNothing);
    await tester.tap(find.text('[ - ]').first);
    await tester.pump();
    expect(container.read(settingsProvider).audioGain, 60);
    expect(find.text('Simulated refresh rate'), findsNothing);
    expect(find.text('Room time'), findsOneWidget);
    final settings = container.read(settingsProvider.notifier);
    settings.setRoomTime(90);
    await tester.pump();
    await tester.tap(find.text('[ + ]').last);
    await tester.pump();
    expect(find.text('23:59 (100%)'), findsOneWidget);
    settings.setRoomTime(10);
    await tester.pump();
    await tester.tap(find.text('[ - ]').last);
    await tester.pump();
    expect(find.text('00:00 (0%)'), findsOneWidget);
    settings.revertToDefaults();
    await tester.pump();
    expect(container.read(settingsProvider).roomOffsetMs, isNull);
    expect(find.byType(CustomizationPanel), findsOneWidget);
    expect(find.text('Customize'), findsOneWidget);
    await tester.ensureVisible(find.text('[ EDIT MESSAGE ]'));
    await tester.pump();
    await tester.tap(find.text('[ EDIT MESSAGE ]'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Hello, Kai! ');
    await tester.pump();
    await tester.tap(find.text('[ SAVE ]'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).bootMessage, 'Hello, Kai!');
    await tester.ensureVisible(find.text('Controls'));
    await tester.pump();
    expect(find.byType(SystemControls), findsOneWidget);
  });
}
