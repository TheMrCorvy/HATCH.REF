import '../plugins/interfaces/plugin_interface.dart';
import 'dart:async';

/// Resolves public numeric scenario IDs to stable persisted scenario keys.
/// Existing Hive saves keep their string keys; server contracts stay numeric.
class ScenarioEngine {
  const ScenarioEngine();

  String? keyForScenario(int scenarioId, List<PluginInterface> plugins) {
    for (final plugin in plugins) {
      if (plugin.pluginScenario == scenarioId) return plugin.pluginKey;
    }
    return null;
  }

  PluginInterface? pluginForScenario(
    String scenarioKey,
    List<PluginInterface> plugins,
  ) {
    for (final plugin in plugins) {
      if (plugin.pluginKey == scenarioKey) return plugin;
    }
    return null;
  }

  Future<void> transition({
    required String targetScenarioKey,
    required int exitDurationMs,
    required int doorCloseDurationMs,
    required void Function(String action, {String? scenarioKey}) present,
  }) async {
    present('walking_out');
    // A 128-pixel kaiju needs at least 900 ms to fully leave the 256-pixel stage.
    final safeExitDurationMs = exitDurationMs < 900 ? 900 : exitDurationMs;
    await Future<void>.delayed(Duration(milliseconds: safeExitDurationMs));
    if (targetScenarioKey == 'main_room') {
      present('closing_door', scenarioKey: targetScenarioKey);
      await Future<void>.delayed(Duration(milliseconds: doorCloseDurationMs));
    }
  }
}
