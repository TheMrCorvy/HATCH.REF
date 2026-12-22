import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../engines/plugin_engine.dart';
import 'models/plugin_snapshot.dart';
export 'models/plugin_snapshot.dart';

/// One instance per boot or test. A failed reload leaves the last snapshot intact.
class PluginRegistry {
  PluginSnapshot? _current;
  PluginSnapshot get current =>
      _current ??
      (throw StateError('Load plugin data before starting the app'));
  Future<PluginSnapshot> loadBundledPocManifest() async {
    final (:manifest, :publicResponse) = await PluginEngine().load();
    replace(manifest: manifest, publicResponse: publicResponse);
    return current;
  }

  void replace({required Object? manifest, required Object? publicResponse}) {
    _current = decodeSnapshot(
      manifest: manifest,
      publicResponse: publicResponse,
    );
  }
}

final pluginRegistryProvider = Provider<PluginSnapshot>(
  (_) => throw StateError('Missing plugin snapshot'),
);
