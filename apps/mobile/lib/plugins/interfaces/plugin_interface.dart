import '../../const/api_routes.dart';

class ActionInterface {
  const ActionInterface({
    required this.actionKey,
    required this.actionId,
    required this.actionLabel,
    required this.actionPlugin,
    required this.pluginId,
    required this.actionRestrictions,
  });

  final String actionKey;
  final int actionId;
  final String actionLabel;
  final String actionPlugin;
  final int pluginId;
  final List<ActionRestriction>? actionRestrictions;

  factory ActionInterface.fromJson(Map<String, Object?> json) {
    final raw = json['action_restrictions'];
    if (raw != null && (raw is! List || raw.any((value) => value is! String))) {
      throw const FormatException(
        'action_restrictions must be null or strings',
      );
    }
    return ActionInterface(
      actionKey: _string(json, 'action_key'),
      actionId: _integer(json, 'action_id'),
      actionLabel: _string(json, 'action_label'),
      actionPlugin: _string(json, 'action_plugin'),
      pluginId: _integer(json, 'plugin_id'),
      actionRestrictions:
          raw == null
              ? null
              : List.unmodifiable(
                (raw as List).cast<String>().map(ActionRestriction.parse),
              ),
    );
  }
}

class PluginInterface {
  const PluginInterface({
    required this.pluginKey,
    required this.pluginId,
    required this.pluginActions,
    required this.pluginScenario,
  });

  final String pluginKey;
  final int pluginId;
  final List<ActionInterface>? pluginActions;
  final int pluginScenario;

  factory PluginInterface.fromJson(Map<String, Object?> json) {
    final raw = json['plugin_actions'];
    if (raw != null && (raw is! List || raw.any((value) => value is! Map))) {
      throw const FormatException('plugin_actions must be null or objects');
    }
    return PluginInterface(
      pluginKey: _string(json, 'plugin_key'),
      pluginId: _integer(json, 'plugin_id'),
      pluginActions:
          raw == null
              ? null
              : List.unmodifiable(
                (raw as List).map(
                  (value) => ActionInterface.fromJson(
                    Map<String, Object?>.from(value as Map),
                  ),
                ),
              ),
      pluginScenario: _integer(json, 'plugin_scenario'),
    );
  }
}

String _string(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Expected $key string');
  }
  return value;
}

int _integer(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('Expected $key integer');
  return value;
}
