import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/app.dart';
import 'package:tamagotchi_mobile/core/dither_engine/dithered_viewport.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_button.dart';

import 'package:tamagotchi_mobile/features/room/logic/room_clock.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';
import 'package:tamagotchi_mobile/state/wall_clock.dart';

void main() {
  testWidgets('resume catches up the sky and sleepers before the next timer', (
    tester,
  ) async {
    final snapshot = await PluginRegistry().loadBundledManifest();
    final storage = OfflineStorageService();
    var now = DateTime(2026, 12, 19, 5, 59, 55);
    final active = KaijuInstance(
      id: const KaijuId('one'),
      kaijuType: const KaijuTypeKey('pipscale'),
      nickname: 'Kai',
      lastInteractionTimestamp: now,
      energy: 0,
    );
    final standby = active.copyWith(
      id: const KaijuId('two'),
      energy: 40,
      currentActionState: 'sleeping',
      sleepCheckpoint: now,
    );
    await storage.writeGame(GameState(ownedKaijus: [active, standby]));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pluginRegistryProvider.overrideWithValue(snapshot),
          offlineStorageProvider.overrideWithValue(storage),
          wallClockProvider.overrideWithValue(() => now),
        ],
        child: const UnixTamagotchiApp(useGoogleFontsNetwork: false),
      ),
    );
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(UnixTamagotchiApp)),
      listen: false,
    );

    await tester.pump();
    DitheredViewport scene() => tester.widget(find.byType(DitheredViewport));
    GameState game() => scope.read(gameStateProvider);
    bool enabled(String label) =>
        tester
            .widget<RetroButton>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(RetroButton),
              ),
            )
            .onPressed !=
        null;
    expect(scene().lighting.isDay, isFalse);
    expect(enabled('EAT'), isFalse);
    await tester.tap(find.text('SLEEP'));
    await tester.pump();
    expect(enabled('SLEEP'), isFalse);
    expect(game().activeKaiju!.energy, 1);
    final logs = game().terminalLogs;

    // Advance wall time without delivering any Flutter frames or Dart timers.
    final lifecycle = tester.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    now = now.add(const Duration(seconds: 19));
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await tester.pump();
    expect(scope.read(roomClockProvider).label, '06:00');
    expect(scene().lighting.isDay, isTrue);
    expect(scene().remainingEntry!.isNegative, isTrue);
    expect(game().activeKaiju!.energy, 16);
    expect(game().ownedKaijus.last.energy, 55);
    expect(enabled('PLAY'), isTrue);
    expect(
      storage.readGame(now: tester.binding.clock.now())!.activeKaiju!.energy,
      16,
    );
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await tester.pump();
    expect(game().activeKaiju!.energy, 16);
    expect(game().terminalLogs, same(logs));
    expect(game().activeKaiju!.hunger, 70);
    now = now.add(const Duration(milliseconds: 4200));
    await tester.pump(const Duration(milliseconds: 4200));
    expect(game().activeKaiju!.energy, 21);

    // Both sleepers finish while the app is suspended. Only the active
    // specimen has just reached its final interval on resume.
    lifecycle(AppLifecycleState.inactive);
    now = now.add(const Duration(seconds: 80));
    lifecycle(AppLifecycleState.resumed);
    await tester.pump();
    expect(scene().action, 'idle');
    expect(scene().scenarioKey, 'main_room');
    expect(enabled('SLEEP'), isFalse);
    expect(enabled('PLAY'), isTrue);
    final rested = game();
    for (final k in rested.ownedKaijus) {
      expect(k.energy, 100);
      expect(k.currentActionState, 'idle');
      expect(k.sleepCheckpoint, isNull);
    }
    expect(rested.terminalLogs, hasLength(logs.length + 2));
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await tester.pump();
    expect(game(), same(rested));
  });
}
