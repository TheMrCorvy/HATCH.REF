import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart' show Box;
import 'package:hive_flutter/hive_flutter.dart' hide Box;
import '../features/settings/settings_state.dart';
import '../models/game_state.dart';
import 'dart:convert';

class OfflineStorageService {
  static const String boxName = 'tamagotchi_offline_box';
  static const String gameStateKey = 'game_state_json';
  static const String settingsStateKey = 'settings_state_json';

  final Box<String>? _box;
  final Map<String, String> _memoryFallback = {};

  OfflineStorageService([this._box]);

  static Future<OfflineStorageService> initialize() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>(boxName);
    return OfflineStorageService(box);
  }

  GameState? readGame({required DateTime now}) {
    final snapshot = _readJsonMap(gameStateKey);
    return snapshot == null ? null : GameState.fromJson(snapshot, now: now);
  }

  Future<void> writeGame(GameState game) =>
      _writeJsonMap(gameStateKey, game.toJson());

  SettingsState readSettings() {
    final map = _readJsonMap(settingsStateKey);
    return map == null ? const SettingsState() : SettingsState.fromJson(map);
  }

  Future<void> writeSettings(SettingsState settings) =>
      _writeJsonMap(settingsStateKey, settings.toJson());

  final _pending = <Future<void>>{};
  void track(Future<void> write) {
    _pending.add(write);
    unawaited(
      write.then<void>(
        (_) {
          _pending.remove(write);
        },
        onError: (Object error, StackTrace stack) {
          _pending.remove(write);
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'offline storage',
            ),
          );
        },
      ),
    );
  }

  Future<void> flush() async {
    await Future.wait(_pending.toList());
  }

  Map<String, Object?>? _readJsonMap(String key) {
    final raw = _box != null ? _box.get(key) : _memoryFallback[key];
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> _writeJsonMap(String key, Map<String, Object?> data) async {
    final encoded = jsonEncode(data);
    if (_box != null && _box.isOpen) {
      await _box.put(key, encoded);
    } else {
      _memoryFallback[key] = encoded;
    }
  }
}
