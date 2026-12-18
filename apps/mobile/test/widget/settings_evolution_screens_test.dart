import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/features/evolution/view/evo_teaser_screen.dart';
import 'package:tamagotchi_mobile/features/settings/view/customization_panel.dart';
import 'package:tamagotchi_mobile/features/settings/view/settings_screen.dart';
import 'package:tamagotchi_mobile/features/settings/view/system_controls.dart';
import 'package:tamagotchi_mobile/features/shared/terminal_sections.dart';
import 'package:tamagotchi_mobile/state/inventory_notifier.dart';

Widget screen(Widget child) => ProviderScope(
    overrides: [activeKaijuProvider.overrideWithValue(null)],
    child: MaterialApp(home: Scaffold(body: child)));

void main() {
  testWidgets('Settings opens diagnostics and switches panels by label',
      (tester) async {
    await tester.pumpWidget(screen(SettingsScreen(onOpenEvoMgr: () {})));
    expect(find.byType(TerminalStripe), findsNWidgets(2));
    expect(find.byType(SystemControls), findsOneWidget);
    await tester.tap(find.text('CUSTOMIZE'));
    await tester.pump();
    expect(find.byType(CustomizationPanel), findsOneWidget);
    await tester.tap(find.text('SYS_DIAG'));
    await tester.pump();
    expect(find.byType(SystemControls), findsOneWidget);
  });

  testWidgets('Evolution preview uses the shared footer stripe',
      (tester) async {
    await tester.pumpWidget(screen(EvoTeaserScreen(onReturn: () {})));
    expect(find.byType(TerminalStripe), findsOneWidget);
  });
}
