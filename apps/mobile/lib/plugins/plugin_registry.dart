import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/age_phase.dart';
import 'models/manifest_fields.dart';
import 'models/action_plugin_config.dart';
import 'models/customization_plugin_config.dart';
import 'models/plugin_bundle_config.dart';
import 'models/scenario_plugin_config.dart';
import 'models/sleep_config.dart';

class PluginRegistry {
  static final PluginRegistry _instance = PluginRegistry._internal();
  factory PluginRegistry() => _instance;
  PluginRegistry._internal();

  final Map<String, PluginBundleConfig> _bundles = {};
  final Map<String, ActionPluginConfig> _actions = {};
  final Map<String, ScenarioPluginConfig> _scenarios = {};
  final Map<String, CustomizationPluginConfig> _customizations = {};

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  Future<void> loadBundledPocManifest([String? overrideJsonString]) async {
    final rawJson =
        overrideJsonString ??
        await rootBundle.loadString(
          'assets/manifests/poc_default_manifest.json',
        );
    final manifest = manifestObject(jsonDecode(rawJson), 'manifest');
    applyBackendManifest(
      activeBundles: manifest.records('plugins', PluginBundleConfig.fromJson),
      activeActions: manifest.records('actions', ActionPluginConfig.fromJson),
      activeScenarios: manifest.records(
        'scenarios',
        ScenarioPluginConfig.fromJson,
      ),
      activeCustomizations: manifest.records(
        'customizations',
        CustomizationPluginConfig.fromJson,
      ),
    );
  }

  void applyBackendManifest({
    List<PluginBundleConfig> activeBundles = const [],
    required List<ActionPluginConfig> activeActions,
    required List<ScenarioPluginConfig> activeScenarios,
    required List<CustomizationPluginConfig> activeCustomizations,
  }) {
    _bundles
      ..clear()
      ..addEntries(
        activeBundles.where((b) => b.isEnabled).map((b) => MapEntry(b.id, b)),
      );

    _actions
      ..clear()
      ..addEntries(
        activeActions.where((a) => a.isEnabled).map((a) => MapEntry(a.id, a)),
      );

    _scenarios
      ..clear()
      ..addEntries(
        activeScenarios.where((s) => s.isEnabled).map((s) => MapEntry(s.id, s)),
      );

    _customizations
      ..clear()
      ..addEntries(
        activeCustomizations
            .where((c) => c.isEnabled)
            .map((c) => MapEntry(c.id, c)),
      );

    _isLoaded = true;
  }

  List<ActionPluginConfig> getEnabledUserActions({
    required AgePhase kaijuPhase,
    List<String> placedFurnitureIds = const [],
  }) {
    return _actions.values.where((action) {
      return action.actionType == ActionType.userTriggered &&
          action.isAgeEligible(kaijuPhase) &&
          action.hasRequiredFurniture(placedFurnitureIds);
    }).toList();
  }

  SleepConfig get sleepConfig {
    final action =
        _actions.values
            .where(
              (a) =>
                  a.actionType == ActionType.userTriggered &&
                  a.parameters['animation_sequence'] == 'sleeping',
            )
            .firstOrNull;
    return SleepConfig.fromParameters(action?.parameters ?? const {});
  }

  ScenarioPluginConfig? getScenario(String id) {
    return _scenarios[id] ?? _scenarios['default_room'];
  }

  List<CustomizationPluginConfig> getCustomizationsByCategory(
    CustomizationCategory category,
  ) {
    return _customizations.values.where((c) => c.category == category).toList();
  }
}

final pluginRegistryProvider = Provider<PluginRegistry>((ref) {
  return PluginRegistry();
});
