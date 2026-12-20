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
    required int sceneFadeDurationMs,
    required int doorCloseDurationMs,
    required void Function(
      String action, {
      String? scenarioKey,
      int? durationMs,
    })
    present,
  }) async {
    // Leave several seconds for a readable walk cycle and full stage exit.
    final safeExitDurationMs = exitDurationMs < 2000 ? 2000 : exitDurationMs;
    final safeFadeMs = sceneFadeDurationMs < 1 ? 1 : sceneFadeDurationMs;
    present('walking_out', durationMs: safeExitDurationMs);
    await Future<void>.delayed(Duration(milliseconds: safeExitDurationMs));
    present('fade_to_black', durationMs: safeFadeMs);
    await Future<void>.delayed(Duration(milliseconds: safeFadeMs));
    present(
      'fade_from_black',
      scenarioKey: targetScenarioKey,
      durationMs: safeFadeMs,
    );
    await Future<void>.delayed(Duration(milliseconds: safeFadeMs));
    if (targetScenarioKey == 'main_room') {
      present(
        'closing_door',
        scenarioKey: targetScenarioKey,
        durationMs: doorCloseDurationMs,
      );
      await Future<void>.delayed(Duration(milliseconds: doorCloseDurationMs));
    }
  }
}
