import '../../const/api_routes.dart';
import '../../models/identifiers.dart';
import '../interfaces/plugin_interface.dart';
import 'action_plugin_config.dart';
import 'customization_plugin_config.dart';
import 'manifest_fields.dart';
import 'plugin_bundle_config.dart';
import 'scenario_plugin_config.dart';
import 'sleep_config.dart';
import 'user_action.dart';

typedef PublishedAction =
    ({UserAction action, ActionInterface metadata, ScenarioKey owner});

final class PluginSnapshot {
  final Map<ActionKey, PublishedAction> actions;
  final Map<ScenarioKey, ScenarioPluginConfig> scenarios;
  final List<PaletteData> palettes;
  final List<BootPreset> greetings;
  final SleepConfig sleepConfig;
  final Duration doorClose;

  PluginSnapshot._(
    Map<ActionKey, PublishedAction> actions,
    Map<ScenarioKey, ScenarioPluginConfig> scenarios,
    List<PaletteData> palettes,
    List<BootPreset> greetings,
    UserAction? sleep,
  ) : actions = Map.unmodifiable(actions),
      scenarios = Map.unmodifiable(scenarios),
      palettes = List.unmodifiable(palettes),
      greetings = List.unmodifiable(greetings),
      sleepConfig = sleep?.sleep ?? const SleepConfig(),
      doorClose = sleep?.travel.door ?? const Duration(milliseconds: 1200);
}

PluginSnapshot decodeSnapshot({
  required Object? manifest,
  required Object? publicResponse,
}) {
  final data = manifestObject(manifest, 'manifest');
  for (final key in ['plugins', 'scenarios', 'actions', 'customizations']) {
    if (data[key] == null) throw FormatException('manifest.$key missing');
  }
  final public = manifestObject(publicResponse, 'publicResponse');
  if (public['plugins'] == null) {
    throw const FormatException('publicResponse.plugins missing');
  }
  final owners = decodeAt(
    'publicResponse',
    () => public.records('plugins', PluginInterface.fromJson),
  );
  final bundles = <BundleId, bool>{};
  for (final (i, b)
      in data.records('plugins', PluginBundleConfig.fromJson).indexed) {
    _unique(bundles.keys, b.id, 'plugins[$i].id');
    bundles[b.id] = b.isEnabled;
  }
  bool active(BundleId? id) =>
      id == null ||
      (bundles[id] ??
          (throw FormatException('plugin_id unknown bundle ${id.value}')));
  final scenarios = <ScenarioKey, ScenarioPluginConfig>{};
  final seen = <ScenarioKey>{};
  for (final (i, s)
      in data.records('scenarios', ScenarioPluginConfig.fromJson).indexed) {
    _unique(seen, s.id, 'scenarios[$i].id');
    seen.add(s.id);
    final enabled = decodeAt('scenarios[$i]', () => active(s.pluginId));
    if (enabled && s.isEnabled) scenarios[s.id] = s;
  }
  final actions = <ActionKey, UserAction?>{};
  for (final (i, c)
      in data.records('actions', ActionPluginConfig.fromJson).indexed) {
    decodeAt('actions[$i]', () {
      final key = ActionKey(c.id);
      _unique(actions.keys, key, 'id');
      final action =
          c.actionType == ActionType.userTriggered
              ? UserAction.decode(c)
              : null;
      actions[key] = active(c.pluginId) && c.isEnabled ? action : null;
      if (actions[key] != null && !seen.contains(action!.destination)) {
        throw const FormatException('target_scenario_id unknown');
      }
    });
  }
  final (palettes, greetings) = _customizations(data, active);
  final published = _join(owners, actions, scenarios, seen);
  final sleepers = published.values
      .map((v) => v.action)
      .where((a) => a.sleep != null);
  if (sleepers.length > 1) {
    throw const FormatException('actions have ambiguous sleep settings');
  }
  return PluginSnapshot._(
    published,
    scenarios,
    palettes,
    greetings,
    sleepers.firstOrNull,
  );
}

void _unique<T>(Iterable<T> keys, T key, String path) {
  if (keys.contains(key)) throw FormatException('$path duplicated: $key');
}

Map<ActionKey, PublishedAction> _join(
  List<PluginInterface> owners,
  Map<ActionKey, UserAction?> effects,
  Map<ScenarioKey, ScenarioPluginConfig> enabled,
  Set<ScenarioKey> known,
) {
  final pluginIds = <PublicPluginId>{};
  final pluginKeys = <PluginKey>{};
  final scenarioIds = <ScenarioId>{};
  final actionIds = <PublicActionId>{};
  final actionKeys = <ActionKey>{};
  final joined = <ActionKey, PublishedAction>{};
  for (final (i, owner) in owners.indexed) {
    final path = 'publicResponse.plugins[$i]';
    final key = ScenarioKey(owner.pluginKey.value);
    if (!pluginIds.add(owner.pluginId) ||
        !pluginKeys.add(owner.pluginKey) ||
        !scenarioIds.add(owner.pluginScenario)) {
      throw FormatException('$path duplicate plugin or scenario');
    }
    if (!known.contains(key)) {
      throw FormatException('$path.plugin_key unknown scenario');
    }
    for (final (j, m)
        in (owner.pluginActions ?? const <ActionInterface>[]).indexed) {
      final where = '$path.plugin_actions[$j]';
      if (m.actionPlugin != owner.pluginKey || m.pluginId != owner.pluginId) {
        throw FormatException('$where owner mismatch');
      }
      if (!actionIds.add(m.actionId) || !actionKeys.add(m.actionKey)) {
        throw FormatException('$where duplicate action');
      }
      if (!effects.containsKey(m.actionKey)) {
        throw FormatException('$where.action_key unknown');
      }
      final action = effects[m.actionKey];
      if (action == null ||
          !enabled.containsKey(key) ||
          !enabled.containsKey(action.destination)) {
        continue;
      }
      if (m.has(ActionRestriction.onlyFromAssociatedScenario) &&
          action.destination != key) {
        throw FormatException('$where conflicting destination');
      }
      joined[m.actionKey] = (action: action, metadata: m, owner: key);
    }
  }
  return joined;
}

(List<PaletteData>, List<BootPreset>) _customizations(
  Map<String, Object?> data,
  bool Function(BundleId?) active,
) {
  final palettes = <PaletteData>[];
  final greetings = <BootPreset>[];
  final customizationIds = <String>{};
  for (final (i, c)
      in data
          .records('customizations', CustomizationPluginConfig.fromJson)
          .indexed) {
    if (!customizationIds.add(c.id)) {
      throw FormatException('customizations[$i].id duplicated');
    }
    final enabled = decodeAt('customizations[$i]', () => active(c.pluginId));
    if (!c.isEnabled || !enabled) continue;
    if (c.category == CustomizationCategory.palette) {
      palettes.add(PaletteData.fromConfig(c));
    }
    if (c.category == CustomizationCategory.bootMessage) {
      greetings.add(
        decodeAt(
          'customizations[$i].render_data',
          () => BootPreset.fromConfig(c),
        ),
      );
    }
  }

  return (palettes, greetings);
}
