import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'plugins/plugin_registry.dart';
import 'engines/plugin_engine.dart';
import 'state/offline_storage_service.dart';
import 'state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await OfflineStorageService.initialize();

  await PluginRegistry().loadBundledPocManifest();
  final availablePlugins = await PluginEngine().loadAvailablePlugins();

  runApp(
    ProviderScope(
      overrides: [
        offlineStorageProvider.overrideWithValue(storage),
        availablePluginsProvider.overrideWith((ref) async => availablePlugins),
      ],
      child: const UnixTamagotchiApp(),
    ),
  );
}
