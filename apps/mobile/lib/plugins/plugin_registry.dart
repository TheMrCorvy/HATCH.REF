import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/age_phase.dart';
import 'models/action_plugin_config.dart';
import 'models/customization_plugin_config.dart';
import 'models/plugin_bundle_config.dart';
import 'models/scenario_plugin_config.dart';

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

  /// Loads `assets/manifests/poc_default_manifest.json` during Milestone 1.1 PoC.
  Future<void> loadBundledPocManifest([String? overrideJsonString]) async {
    final rawJson = overrideJsonString ??
        await rootBundle
            .loadString('assets/manifests/poc_default_manifest.json');
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;

    final bundles = (decoded['plugins'] as List? ?? [])
        .whereType<Map>()
        .map((m) => PluginBundleConfig.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    final scenarios = (decoded['scenarios'] as List? ?? [])
        .whereType<Map>()
        .map((m) => ScenarioPluginConfig.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    final actions = (decoded['actions'] as List? ?? [])
        .whereType<Map>()
        .map((m) => ActionPluginConfig.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    final customizations = (decoded['customizations'] as List? ?? [])
        .whereType<Map>()
        .map((m) =>
            CustomizationPluginConfig.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    applyBackendManifest(
      activeBundles: bundles,
      activeActions: actions,
      activeScenarios: scenarios,
      activeCustomizations: customizations,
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
