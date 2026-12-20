import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/sprite_engine/room_lighting.dart';
import '../../../models/kaiju_state.dart';
import '../../../plugins/models/manifest_fields.dart';
import '../../../plugins/models/sleep_config.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/wall_clock.dart';
import 'room_clock.dart';

typedef RoomScene =
    ({
      KaijuInstance kaiju,
      String scenarioKey,
      KaijuDefinition type,
      RoomLighting lighting,
      SleepConfig sleep,
      Duration? remainingEntry,
      int doorCloseDurationMs,
      int transitionDurationMs,
    });

final roomSceneProvider = Provider.autoDispose<RoomScene?>((ref) {
  final kaiju = ref.watch(activeKaijuProvider);
  if (kaiju == null) return null;
  final registry = ref.watch(pluginRegistryProvider);
  final params =
      registry.getScenario(kaiju.activeScenarioId)?.parameters ?? const {};
  final sleepAction =
      registry
          .getEnabledUserActions(kaijuPhase: kaiju.agePhase)
          .where((action) => action.id == 'sleep')
          .firstOrNull;
  final configuredDoorCloseMs =
      sleepAction?.parameters['door_close_ms'] as int? ?? 1200;
  return (
    kaiju: kaiju,
    scenarioKey:
        kaiju.activeScenarioId == 'default_room'
            ? 'main_room'
            : kaiju.activeScenarioId,
    type: getKaijuDefinition(kaiju.kaijuType),
    sleep: registry.sleepConfig,
    remainingEntry: kaiju.sleepCheckpoint?.difference(
      ref.watch(wallClockProvider)(),
    ),
    doorCloseDurationMs:
        configuredDoorCloseMs > 0 ? configuredDoorCloseMs : 1200,
    transitionDurationMs:
        ref.read(gameStateProvider.notifier).presentationDurationMs,
    lighting: RoomLighting.at(
      ref.watch(roomClockProvider).minute,
      sunrise: params.integer('sunrise_minute', fallback: 360),
      sunset: params.integer('sunset_minute', fallback: 1080),
    ),
  );
});
