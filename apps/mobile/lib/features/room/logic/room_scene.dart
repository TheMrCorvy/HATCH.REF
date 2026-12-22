import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/sprite_engine/room_lighting.dart';
import '../../../models/kaiju_state.dart';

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
      Duration elapsedTravel,
    });

final roomSceneProvider = Provider.autoDispose<RoomScene?>((ref) {
  final kaiju = ref.watch(activeKaijuProvider);
  if (kaiju == null) return null;
  final registry = ref.watch(pluginRegistryProvider);
  final lighting = registry.scenarios[kaiju.activeScenarioId]?.lighting;
  final travel = ref.read(gameStateProvider.notifier).travelFor(kaiju.id);
  final duration = travel?.duration;
  return (
    kaiju: kaiju,
    scenarioKey: kaiju.activeScenarioId.value,
    type: getKaijuDefinition(kaiju.kaijuType.value),
    sleep: registry.sleepConfig,
    remainingEntry: kaiju.sleepCheckpoint?.difference(
      ref.watch(wallClockProvider)(),
    ),
    doorCloseDurationMs:
        kaiju.currentActionState == 'closing_door' && duration != null
            ? duration.inMilliseconds
            : registry.doorClose.inMilliseconds,
    elapsedTravel: travel?.elapsed ?? Duration.zero,
    transitionDurationMs: duration?.inMilliseconds ?? 300,
    lighting: RoomLighting.at(
      ref.watch(roomClockProvider).minute,
      sunrise: lighting?.sunrise ?? 360,
      sunset: lighting?.sunset ?? 1080,
    ),
  );
});
