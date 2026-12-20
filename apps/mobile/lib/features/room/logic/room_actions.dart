import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../plugins/executors/action_requirements.dart';
import '../../../plugins/models/action_plugin_config.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../engines/action_engine.dart';
import '../../../engines/plugin_engine.dart';
import '../../../engines/scenario_engine.dart';
import '../../../plugins/interfaces/plugin_interface.dart';
import '../../../plugins/models/manifest_fields.dart';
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
  final registry = ref.watch(pluginRegistryProvider);
  final actions = registry.getEnabledUserActions(kaijuPhase: kaiju.agePhase);
  final pluginData =
      ref.watch(availablePluginsProvider).asData?.value ??
      const <PluginInterface>[];
  final declaredActions = ref
      .watch(actionEngineProvider)
      .actionsForScenario(
        activeScenarioKey:
            kaiju.activeScenarioId == 'default_room'
                ? 'main_room'
                : kaiju.activeScenarioId,
        plugins: pluginData,
      );

  Future<void> run(
    ActionPluginConfig action,
    String targetScenario, {
    required bool changeScenario,
  }) async {
    final game = ref.read(gameStateProvider.notifier);
    final kaijuNow = ref.read(activeKaijuProvider);
    if (kaijuNow == null) return;
    if (ScenarioEngine.transitionStates.contains(kaijuNow.currentActionState)) {
      return;
    }
    ref.read(settingsProvider.notifier).triggerKeystrokeFeedback();
    final isScenarioChange =
        changeScenario &&
        kaijuNow.activeScenarioId != targetScenario &&
        !(kaijuNow.activeScenarioId == 'default_room' &&
            targetScenario == 'main_room');
    if (isScenarioChange) {
      final transitionMs = action.parameters.integer(
        'scenario_transition_ms',
        fallback: 2200,
      );
      await const ScenarioEngine().transition(
        targetScenarioKey: targetScenario,
        wakeDurationMs:
            kaijuNow.isSleeping ? registry.sleepConfig.wake.inMilliseconds : 0,
        exitDurationMs: transitionMs,
        sceneFadeDurationMs: action.parameters.integer(
          'scene_fade_ms',
          fallback: 800,
        ),
        doorCloseDurationMs: action.parameters.integer(
          'door_close_ms',
          fallback: 1200,
        ),
        present: game.setActionPresentation,
      );
    }
    game.executePluginAction(action.copyWith(targetScenarioId: targetScenario));
  }

  final isTransitioning = ScenarioEngine.transitionStates.contains(
    kaiju.currentActionState,
  );
  return [
    for (final declared in declaredActions)
      if (actions
              .where((item) => item.id == declared.action.actionKey)
              .firstOrNull
          case final action?)
        (
          label: declared.action.actionLabel,
          icon: _icon(action.parameters['icon']),
          active: kaiju.currentActionState == action.animation,
          execute:
              !isTransitioning &&
                      action.blockReason(kaiju, actions) == null &&
                      declared.targetScenarioKey != null
                  ? () => run(
                    action,
                    declared.targetScenarioKey!,
                    changeScenario: !declared.isAllowedHere,
                  )
                  : null,
        ),
  ];
});
