import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/sprite_engine/room_lighting.dart';
import '../../../models/kaiju_state.dart';
import '../../../models/identifiers.dart';
import '../../../plugins/city/city_frame.dart';

import '../../../plugins/models/sleep_config.dart';
import '../../../plugins/scene_element.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/wall_clock.dart';
import 'room_clock.dart';

// Keep the visual clock across viewport disposal, reset it on a new game.
final _cityTimeline = Provider.family<CityTimeline, KaijuId>((ref, id) {
  ref.watch(gameStateProvider.notifier);
  final city =
      ref.watch(pluginRegistryProvider).scenarios[const ScenarioKey('city')];
  return CityTimeline(city?.rebuildMs ?? defaultRebuildMs);
});

typedef RoomScene =
    ({
      KaijuInstance kaiju,
      String scenarioKey,
      CityTimeline city,
      List<SceneElement>? elements,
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
  final scenario = registry.scenarios[kaiju.activeScenarioId];
  final lighting = scenario?.lighting;
  final game = ref.read(gameStateProvider.notifier);
  final travel = game.travelFor(kaiju.id);
  final duration = travel?.duration ?? game.transientDuration(kaiju.id);
  return (
    kaiju: kaiju,
    scenarioKey: kaiju.activeScenarioId.value,
    city: ref.watch(_cityTimeline(kaiju.id)),
    elements: scenario?.elements,
    type: getKaijuDefinition(kaiju.kaijuType.value),
    sleep: registry.sleepConfig,
    remainingEntry:
        travel?.entryAtWake ??
        kaiju.sleepCheckpoint?.difference(ref.watch(wallClockProvider)()),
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
