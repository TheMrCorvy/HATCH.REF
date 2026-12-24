import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_definition.dart';
import 'package:tamagotchi_mobile/models/game_state.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';

final startTime = DateTime.utc(2026, 1, 1, 12);

GameState? fixture(String name) {
  if (name == 'fresh') return null;
  if (name == 'insufficient-credits') return GameState(credits: 0);
  if (!const {'room', 'sleeping-kaiju', 'city', 'roster'}.contains(name)) {
    throw ArgumentError('Unknown scenario $name');
  }
  final sleeping = name == 'sleeping-kaiju';
  final roster = [
    for (final (i, type) in kaijuCatalog.indexed.take(name == 'roster' ? 2 : 1))
      KaijuInstance(
        id: KaijuId('lab-$i'),
        kaijuType: KaijuTypeKey(type.kaijuType),
        nickname: i == 0 ? 'Kai' : 'Mio',
        lastInteractionTimestamp: startTime,
        activeScenarioId: ScenarioKey(name == 'city' ? 'city' : 'main_room'),
        currentActionState: sleeping ? 'sleeping' : 'idle',
        energy: sleeping ? 10 : 80,
        sleepCheckpoint: sleeping ? startTime : null,
      ),
  ];
  return GameState(ownedKaijus: roster, activeKaijuId: roster.first.id);
}

Map<String, Object?> describePlugins(PluginSnapshot plugins) => {
  'scenarios': plugins.scenarios.keys.map((k) => k.value).toList(),
  'palettes': {for (final p in plugins.palettes) p.id.value: p.colors},
  'greetings': [for (final g in plugins.greetings) g.message],
  'actions': {
    for (final entry in plugins.actions.values)
      entry.action.key.value: {
        'owner': entry.owner.value,
        'destination': entry.action.destination.value,
        'label': entry.metadata.actionLabel,
        'minimumEnergy': entry.action.minimumEnergy,
        'hunger': entry.action.delta.hunger,
        'energy': entry.action.delta.energy,
        'happiness': entry.action.delta.happiness,
        'durationMs': entry.action.duration.inMilliseconds,
        'blockers': entry.action.blockers,
      },
  },
  'sleepIntervalMs': plugins.sleepConfig.interval.inMilliseconds,
  'sleepGain': plugins.sleepConfig.gain,
  'catalog': {for (final k in kaijuCatalog) k.itemId: k.priceCredits},
};
