import '../const/api_routes.dart';
import '../plugins/interfaces/plugin_interface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'scenario_engine.dart';

class AvailablePluginAction {
  const AvailablePluginAction({
    required this.action,
    required this.isAllowedHere,
    required this.targetScenarioKey,
  });

  final ActionInterface action;
  final bool isAllowedHere;
  final String? targetScenarioKey;
}

/// Applies declared restrictions and exposes public actions across plugins.
class ActionEngine {
  const ActionEngine({this.scenarios = const ScenarioEngine()});
  final ScenarioEngine scenarios;

  List<AvailablePluginAction> actionsForScenario({
    required String activeScenarioKey,
    required List<PluginInterface> plugins,
  }) {
    final publicActions = <String, ActionInterface>{};
    for (final plugin in plugins) {
      for (final action in plugin.pluginActions ?? const <ActionInterface>[]) {
        final isOwnerScenario = plugin.pluginKey == activeScenarioKey;
        final isPublic =
            action.actionRestrictions?.contains(
              ActionRestriction.pluginsShouldKnowPublicActionInfo,
            ) ??
            false;
        if (isOwnerScenario || isPublic) {
          publicActions.putIfAbsent(action.actionKey, () => action);
        }
      }
    }

    return List.unmodifiable(
      publicActions.values.map((action) {
        final target =
            plugins
                .where(
                  (plugin) =>
                      plugin.pluginKey == action.actionPlugin &&
                      plugin.pluginId == action.pluginId,
                )
                .firstOrNull;
        final targetKey = target?.pluginKey;
        final requiresAssociated =
            action.actionRestrictions?.contains(
              ActionRestriction.onlyFromAssociatedScenario,
            ) ??
            false;
        return AvailablePluginAction(
          action: action,
          isAllowedHere: !requiresAssociated || activeScenarioKey == targetKey,
          targetScenarioKey:
              target == null
                  ? null
                  : requiresAssociated
                  ? scenarios.keyForScenario(target.pluginScenario, plugins)
                  : activeScenarioKey,
        );
      }),
    );
  }
}

final actionEngineProvider = Provider<ActionEngine>(
  (ref) => const ActionEngine(),
);
