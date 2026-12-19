import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../plugins/executors/action_requirements.dart';
import '../../../plugins/models/action_plugin_config.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';

typedef RoomAction =
    ({String label, IconData icon, bool active, VoidCallback? execute});

IconData _icon(Object? name) => switch (name) {
  'meal' => Icons.restaurant,
  'moon' => Icons.bedtime_outlined,
  'game' => Icons.sports_esports_outlined,
  _ => Icons.terminal_sharp,
};

final roomActionsProvider = Provider.autoDispose<List<RoomAction>>((ref) {
  final kaiju = ref.watch(activeKaijuProvider);
  if (kaiju == null) return const [];
  final actions = ref
      .watch(pluginRegistryProvider)
      .getEnabledUserActions(kaijuPhase: kaiju.agePhase);

  void run(ActionPluginConfig action) {
    ref.read(settingsProvider.notifier).triggerKeystrokeFeedback();
    ref.read(gameStateProvider.notifier).executePluginAction(action);
  }

  return [
    for (final action in actions)
      (
        label: action.displayName,
        icon: _icon(action.parameters['icon']),
        active: kaiju.currentActionState == action.animation,
        execute:
            action.blockReason(kaiju, actions) == null
                ? () => run(action)
                : null,
      ),
  ];
});
