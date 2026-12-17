import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/app.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Full PoC end-to-end user flow: Shop -> Room -> Actions -> Swap -> Conf -> EvoMgr',
      (tester) async {
    await PluginRegistry().loadBundledPocManifest();
    final storage = OfflineStorageService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          offlineStorageProvider.overrideWithValue(storage),
        ],
        child: const UnixTamagotchiApp(useGoogleFontsNetwork: false),
      ),
    );
    await tester.pump();

    // 1. Starts on 02:SHOP with 240 CR because no Kaijus are owned yet
    expect(find.text('CREDITS: 240 CR'), findsOneWidget);
    expect(find.text('[ > ACQUIRE ]'), findsOneWidget);

    // 2. Acquire Godzilla (120 CR) -> auto-navigates to 01:ROOM
    await tester.tap(find.text('[ > ACQUIRE ]'));
    await tester.pump();

    expect(find.text('CR: 120'), findsOneWidget);
    expect(find.text('VITALS.ENERGY'), findsOneWidget);
    expect(find.text('VITALS.SATUR'), findsOneWidget);
    expect(find.text('VITALS.JOY'), findsOneWidget);

    // 3. Execute [ > EAT ] action from dynamic plugin bar
    expect(find.text('[ > EAT ]'), findsOneWidget);
    expect(find.text('[ > SLEEP ]'), findsOneWidget);
    expect(find.text('[ > PLAY ]'), findsOneWidget);

    await tester.tap(find.text('[ > EAT ]'));
    await tester.pump();

    // Hunger 80 + 25 -> 100%, Energy 80 - 5 -> 75%, Joy 80 + 5 -> 85%
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);

    // Let action duration timer elapse cleanly
    await tester.pump(const Duration(seconds: 4));

    // 4. Navigate to [03:SWAP] and verify active specimen card
    await tester.tap(find.text('[03:SWAP]'));
    await tester.pump();
    expect(find.text('* ACTIVE SPECIMEN IN HABITAT'), findsOneWidget);

    // 5. Navigate to [04:CONF], switch to CUSTOMIZE sub-tab, select AMBER_MONITOR
    await tester.tap(find.text('[04:CONF]'));
    await tester.pump();
    expect(find.text('SYS_DIAG'), findsOneWidget);
    expect(find.text('CUSTOMIZE'), findsOneWidget);

    await tester.tap(find.text('CUSTOMIZE'));
    await tester.pump();
    expect(find.textContaining('AMBER_MONITOR'), findsOneWidget);
    await tester.tap(find.textContaining('AMBER_MONITOR'));
    await tester.pump();

    // 6. Switch back to SYS_DIAG and open EVO_MGR teaser
    await tester.tap(find.text('SYS_DIAG'));
    await tester.pump();
    await tester.ensureVisible(find.text('[ > EVO_MGR // GROWTH_TIMELINE ]'));
    await tester.pump();
    await tester.tap(find.text('[ > EVO_MGR // GROWTH_TIMELINE ]'));
    await tester.pump();

    expect(find.text('HISTORICAL_EVOLUTION'), findsOneWidget);
    await tester.tap(find.text('[ RETURN ]'));
    await tester.pump();
  });
}
