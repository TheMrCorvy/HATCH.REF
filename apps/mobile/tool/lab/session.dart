import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tamagotchi_mobile/app.dart';
import 'package:tamagotchi_mobile/features/room/logic/room_clock.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/state/game_transitions.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
import 'package:tamagotchi_mobile/state/offline_storage_service.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';
import 'package:tamagotchi_mobile/state/wall_clock.dart';
import 'fixtures.dart';
import 'view.dart';

typedef Json = Map<String, Object?>;

class Lab {
  final PluginSnapshot plugins;
  final errors = <String>[];
  ProviderContainer? _scope;
  ProviderContainer get scope => _scope!;
  GameState get game => scope.read(gameStateProvider);
  SettingsState get settings => scope.read(settingsProvider);
  DateTime now = startTime;
  Lab(this.plugins);

  Future<void> load(String name, {String? palette, bool night = false}) async {
    if (palette != null &&
        !plugins.palettes.any((p) => p.id.value == palette)) {
      throw ArgumentError('Unknown palette $palette');
    }
    final initial = fixture(name);
    now = startTime;
    errors.clear();
    await mount(
      initial,
      SettingsState(
        activePaletteId: PaletteId(palette ?? plugins.palettes.first.id.value),
        roomOffsetMs:
            night ? RoomOffset(12 * Duration.millisecondsPerHour) : null,
      ),
    );
  }

  Future<void> mount(GameState? initial, SettingsState prefs) async {
    final storage = OfflineStorageService();
    if (initial != null) await storage.writeGame(initial);
    await storage.writeSettings(prefs);
    final old = _scope;
    final next = ProviderContainer(
      overrides: [
        offlineStorageProvider.overrideWithValue(storage),
        pluginRegistryProvider.overrideWithValue(plugins),
        wallClockProvider.overrideWithValue(() => now),
      ],
    );
    _scope = next;
    runApp(
      RepaintBoundary(
        key: surface,
        child: UncontrolledProviderScope(
          key: ObjectKey(next),
          container: next,
          child: const UnixTamagotchiApp(useGoogleFontsNetwork: false),
        ),
      ),
    );
    // Dispose timers only after the old widget tree has detached.
    await Future<void>.delayed(Duration.zero);
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
    await WidgetsBinding.instance.endOfFrame.timeout(
      const Duration(seconds: 3),
    );
  }

  Json state() => {
    'lifecycle': WidgetsBinding.instance.lifecycleState?.name,
    ...game.toJson(),
    'active': game.activeKaiju?.toJson(),
    'settings': settings.toJson(),
    'now': now.toIso8601String(),
    'roomTime': RoomClock.at(now, settings.roomOffsetMs).label,
    'errors': errors,
    ...inspectView(),
  };

  Future<Json> command(String op, Json args) async {
    switch (op) {
      case 'state':
        break;
      case 'plugins':
        return describePlugins(plugins);
      case 'errors':
        return {'errors': errors};
      case 'scenario':
        await load(
          args['name']! as String,
          palette: args['palette'] as String?,
        );
      case 'reset':
        await load('fresh');
      case 'stats':
        final k = game.activeKaiju;
        if (k == null) {
          throw StateError('Load a scenario with a companion first.');
        }
        final next = k.copyWith(
          hunger: args['hunger'] as int?,
          energy: args['energy'] as int?,
          happiness: args['happiness'] as int?,
        );
        await mount(game.replaceSpecimen(next), settings);
      case 'credits':
        await mount(game.copyWith(credits: args['amount']! as int), settings);
      case 'advance':
        final before = game;
        now = now.add(Duration(seconds: args['seconds']! as int));
        if (args['resume'] != true) {
          await mount(before, settings);
        } else if (WidgetsBinding.instance.lifecycleState ==
            AppLifecycleState.resumed) {
          scope.invalidate(roomClockProvider);
          scope.read(gameStateProvider.notifier).resumeSleepRecovery();
        }
      case 'set':
        final ms = (args['minute']! as int) * Duration.millisecondsPerMinute;
        final offset = RoomOffset(
          (ms - now.millisecondsSinceEpoch) % Duration.millisecondsPerDay,
        );
        scope.read(settingsProvider.notifier).setRoomOffset(offset);
      default:
        throw ArgumentError('Unknown command $op');
    }
    return state();
  }
}
