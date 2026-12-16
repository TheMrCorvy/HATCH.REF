import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'plugins/plugin_registry.dart';
import 'state/offline_storage_service.dart';
import 'state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize offline Hive binary storage
  final storage = await OfflineStorageService.initialize();

  // 2. Load bundled PoC data-driven plugin manifest
  await PluginRegistry().loadBundledPocManifest();

  runApp(
    ProviderScope(
      overrides: [
        offlineStorageProvider.overrideWithValue(storage),
      ],
      child: const UnixTamagotchiApp(),
    ),
  );
}
