import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'plugins/plugin_registry.dart';

import 'state/offline_storage_service.dart';
import 'state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await OfflineStorageService.initialize();

  final snapshot = await PluginRegistry().loadBundledPocManifest();

  runApp(
    ProviderScope(
      overrides: [
        offlineStorageProvider.overrideWithValue(storage),
        pluginRegistryProvider.overrideWithValue(snapshot),
      ],
      child: const UnixTamagotchiApp(),
    ),
  );
}
