import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/app.dart';
import 'package:tamagotchi_mobile/core/dither_engine/dithered_viewport.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_definition.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_button.dart';
import 'package:tamagotchi_mobile/core/widgets/system_header_bar.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Inspect, cancel, acquire, care, view standby growth and deploy',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final snapshot = await PluginRegistry().loadBundledPocManifest();
      final storage = OfflineStorageService();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pluginRegistryProvider.overrideWithValue(snapshot),
            offlineStorageProvider.overrideWithValue(storage),
          ],
          child: const UnixTamagotchiApp(useGoogleFontsNetwork: false),
        ),
      );

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pump();
        await tester.tap(finder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(find.text('PID: 8832'), findsOneWidget);
      }

      Future<void> travel(String destination, {bool wake = false}) async {
        DitheredViewport scene() =>
            tester.widget(find.byType(DitheredViewport));
        // tap() has already advanced the first presentation by 400 ms.
        var elapsed = 400;
        Future<void> finish(String action) async {
          expect(scene().action, action);
          final remaining = scene().transitionDurationMs - elapsed;
          await tester.pump(Duration(milliseconds: remaining));
          elapsed = 0;
        }

        if (wake) await finish('waking');
        await finish('walking_out');
        await finish('fade_to_black');
        expect(scene().scenarioKey, destination);
        await finish('fade_from_black');
        if (destination == 'main_room') await finish('closing_door');
        await tester.pump();
      }

      final prices = find.text('120 CR');
      final acquire = find.text('[ ACQUIRE ]');
      expect(find.text('Credits: 240'), findsOneWidget);
      expect(acquire, findsNothing);
      expect(
        find.text(cyberGodzillaDefinition.traitsDescription),
        findsNothing,
      );
      await tap(find.text('Cyber Godzilla'));
      expect(
        find.text(cyberGodzillaDefinition.traitsDescription),
        findsOneWidget,
      );
      expect(acquire, findsNothing);
      await tap(prices.last);
      expect(find.text('Acquire Cyber Godzilla?'), findsOneWidget);
      await tap(find.text('[ CANCEL ]'));
      expect(storage.readGame(now: tester.binding.clock.now()), isNull);
      expect(find.text('Credits: 240'), findsOneWidget);

      await tap(prices.first);
      expect(find.text('Acquire Godzilla?'), findsOneWidget);
      await tap(acquire);
      expect(find.text('Credits: 120'), findsOneWidget);
      expect(find.text('Type: Godzilla'), findsOneWidget);
      expect(find.byType(SystemFooterBar), findsNothing);
      final pid = tester.getCenter(find.text('PID: 8832'));
      final credits = tester.getCenter(find.text('Credits: 120'));
      expect(pid.dx, lessThan(credits.dx));
      expect(pid.dy, closeTo(credits.dy, 1));
      expect(find.text('SLEEP'), findsOneWidget);
      expect(find.text('PLAY'), findsOneWidget);
      tester.view.physicalSize = const Size(320, 516);
      await tester.pump();
      for (final (action, icon) in const [
        ('EAT', Icons.restaurant),
        ('SLEEP', Icons.bedtime_outlined),
        ('PLAY', Icons.sports_esports_outlined),
      ]) {
        final label = find.text(action);
        expect(label.hitTestable(), findsOneWidget);
        final button = find.ancestor(
          of: label,
          matching: find.byType(RetroButton),
        );
        final symbol = find.descendant(of: button, matching: find.byIcon(icon));
        final bounds = tester.getRect(symbol);
        expect(bounds.right, lessThan(tester.getRect(label).left));
        expect(bounds.center.dy, closeTo(tester.getCenter(label).dy, 1));
        expect(tester.getRect(button).contains(bounds.center), isTrue);
      }
      tester.view.physicalSize = const Size(360, 720);
      await tester.pump();
      await tap(find.text('EAT'));
      await travel('city');
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(
        find.textContaining('Fullness +20%').hitTestable(),
        findsOneWidget,
      );
      await tap(find.text('SLEEP'));
      await travel('main_room');
      final sleepButton = find.ancestor(
        of: find.text('SLEEP'),
        matching: find.byType(RetroButton),
      );
      expect(tester.widget<RetroButton>(sleepButton).onPressed, isNull);
      expect(find.textContaining('fell asleep').hitTestable(), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tap(find.text('PLAY'));
      await travel('city', wake: true);
      expect(tester.widget<RetroButton>(sleepButton).onPressed, isNotNull);
      expect(
        find.textContaining('smashed toy tanks').hitTestable(),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));

      await tap(find.text('[SHOP]'));
      await tap(prices.last);
      await tap(acquire);
      final owned =
          storage.readGame(now: tester.binding.clock.now())!.ownedKaijus;
      expect(owned, hasLength(2));
      expect(owned.last.kaijuType.value, 'cyber_godzilla');
      expect(find.text('Credits: 0'), findsOneWidget);
      await tap(find.text('[SHOP]'));
      await tap(prices.last);
      final button = find.ancestor(
        of: acquire,
        matching: find.byType(RetroButton),
      );
      expect(tester.widget<RetroButton>(button).onPressed, isNull);
      expect(find.textContaining('need 120 more'), findsOneWidget);
      await tap(find.text('[ CANCEL ]'));

      await tap(find.text('[SWAP]'));
      expect(find.byType(SystemHeaderBar), findsNothing);
      expect(find.text('[ DEPLOYED ]'), findsOneWidget);
      await tap(find.text('[ VIEW GROWTH ]').last);
      expect(find.text(owned.last.nickname), findsOneWidget);
      expect(find.text('Growth stage: Child'), findsOneWidget);
      expect(find.text('Joy over a week (example)'), findsOneWidget);
      expect(
        storage.readGame(now: tester.binding.clock.now())!.activeKaijuId,
        owned.first.id,
      );
      await tap(find.text('[ BACK ]'));
      await tap(find.text('[ DEPLOY ]'));
      expect(find.text('Type: Cyber Godzilla'), findsOneWidget);
      expect(
        storage.readGame(now: tester.binding.clock.now())!.activeKaijuId,
        owned.last.id,
      );

      await tap(find.text('[CONF]'));
      expect(find.byType(SystemHeaderBar), findsNothing);
      expect(find.text('Customize'), findsOneWidget);
      await tap(find.text('AMBER MONITOR'));
      expect(
        storage.readSettings().activePaletteId.value,
        'palette_amber_monitor',
      );
      await tap(find.text('[ VIEW GROWTH ]'));
      expect(find.text(owned.last.nickname), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Controls'), findsOneWidget);
    },
  );
}
