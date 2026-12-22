import '../../const/api_routes.dart';
import '../../models/identifiers.dart';
import '../models/manifest_fields.dart';

class ActionInterface {
  final ActionKey actionKey;
  final PublicActionId actionId;
  final String actionLabel;
  final PluginKey actionPlugin;
  final PublicPluginId pluginId;
  final List<ActionRestriction>? actionRestrictions;

  ActionInterface.fromJson(Map<String, Object?> json)
    : actionKey = ActionKey(json.requiredText('action_key')),
      actionId = PublicActionId(_id(json, 'action_id')),
      actionLabel = json.requiredText('action_label'),
      actionPlugin = PluginKey(json.requiredText('action_plugin')),
      pluginId = PublicPluginId(_id(json, 'plugin_id')),
      actionRestrictions =
          json['action_restrictions'] == null
              ? null
              : List.unmodifiable([
                for (final entry in json.items('action_restrictions'))
                  if (entry is String)
                    ActionRestriction.parse(entry)
                  else
                    throw const FormatException(
                      'action_restrictions must be strings',
                    ),
              ]);
  bool has(ActionRestriction rule) =>
      actionRestrictions?.contains(rule) ?? false;
}

class PluginInterface {
  final PluginKey pluginKey;
  final PublicPluginId pluginId;
  final List<ActionInterface>? pluginActions;
  final ScenarioId pluginScenario;
  PluginInterface.fromJson(Map<String, Object?> json)
    : pluginKey = PluginKey(json.requiredText('plugin_key')),
      pluginId = PublicPluginId(_id(json, 'plugin_id')),
      pluginActions =
          json['plugin_actions'] == null
              ? null
              : json.records('plugin_actions', ActionInterface.fromJson),
      pluginScenario = ScenarioId(_id(json, 'plugin_scenario'));
}

int _id(Map<String, Object?> json, String key) =>
    json.optional<int>(key) ??
    (throw FormatException('$key must be an integer'));
