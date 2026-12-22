import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/care_outcome.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../engines/action_engine.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';

typedef RoomAction =
    ({
      String label,
      IconData icon,
      bool active,
      Future<CareOutcome> Function()? execute,
    });
IconData _icon(String? name) => switch (name) {
  'meal' => Icons.restaurant,
  'moon' => Icons.bedtime_outlined,
  'game' => Icons.sports_esports_outlined,
  _ => Icons.terminal_sharp,
};

final roomActionsProvider = Provider.autoDispose<List<RoomAction>>((ref) {
  final kaiju = ref.watch(activeKaijuProvider);
  if (kaiju == null) return const [];
  final registry = ref.watch(pluginRegistryProvider);
  return [
    for (final entry in visibleActions(kaiju, registry))
      (
        label: entry.metadata.actionLabel,
        icon: _icon(entry.action.icon),
        active: kaiju.currentActionState == entry.action.animation,
        execute: switch (resolveCare(
          target: kaiju,
          key: entry.action.key,
          snapshot: registry,
        )) {
          Blocked() => null,
          ReadyHere() || TravelTo() => () {
            ref.read(settingsProvider.notifier).triggerKeystrokeFeedback();
            return ref
                .read(gameStateProvider.notifier)
                .executePluginAction(entry.action.key);
          },
        },
      ),
  ];
});
