import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../const/api_routes.dart';
import '../handlers/call_fake_backend_handler.dart';
import '../plugins/interfaces/plugin_interface.dart';

class PluginEngine {
  Future<List<PluginInterface>> loadAvailablePlugins() async {
    final response = await callFakeBackendHandler(ApiRoute.plugins);
    final raw = response['plugins'];
    if (raw is! List || raw.any((entry) => entry is! Map)) {
      throw const FormatException('Backend response plugins must be a list');
    }
    final plugins = raw
        .map(
          (entry) =>
              PluginInterface.fromJson(Map<String, Object?>.from(entry as Map)),
        )
        .toList(growable: false);
    final ids = <int>{};
    final keys = <String>{};
    for (final plugin in plugins) {
      if (!ids.add(plugin.pluginId) || !keys.add(plugin.pluginKey)) {
        throw const FormatException('Plugin IDs and keys must be unique');
      }
    }
    return List.unmodifiable(plugins);
  }
}

final pluginEngineProvider = Provider<PluginEngine>((ref) => PluginEngine());
final availablePluginsProvider = FutureProvider<List<PluginInterface>>((ref) {
  return ref.watch(pluginEngineProvider).loadAvailablePlugins();
});
