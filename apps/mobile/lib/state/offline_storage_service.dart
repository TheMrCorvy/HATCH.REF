import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class OfflineStorageService {
  static const String boxName = 'tamagotchi_poc_box';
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

  Map<String, dynamic>? readJsonMap(String key) {
    final raw = _box != null ? _box.get(key) : _memoryFallback[key];
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> data) async {
    final encoded = jsonEncode(data);
    if (_box != null && _box.isOpen) {
      await _box.put(key, encoded);
    } else {
      _memoryFallback[key] = encoded;
    }
  }
}
