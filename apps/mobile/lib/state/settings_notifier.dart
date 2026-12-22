import 'dart:async';
import '../models/identifiers.dart';
import '../features/settings/settings_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'offline_storage_service.dart';
import 'wall_clock.dart';
export '../features/settings/settings_state.dart';

final offlineStorageProvider = Provider<OfflineStorageService>((ref) {
  return OfflineStorageService();
});

class SettingsNotifier extends StateNotifier<SettingsState> {
  final OfflineStorageService _storage;

  final DateTime Function() now;
  SettingsNotifier(this._storage, {this.now = DateTime.now})
    : super(_storage.readSettings());

  void _save(SettingsState preferences) {
    state = preferences;
    _storage.track(_storage.writeSettings(state));
  }

  void triggerKeystrokeFeedback() {
    if (!state.isMuted && state.audioGain > 0) {
      unawaited(SystemSound.play(SystemSoundType.click));
    }
    unawaited(HapticFeedback.selectionClick());
  }

  void setAudioGain(int gain) {
    _save(state.copyWith(audioGain: gain, isMuted: gain <= 0));
  }

  void setRoomOffset(RoomOffset offsetMs) {
    _save(state.copyWith(roomOffsetMs: offsetMs));
  }

  void selectPalette(PaletteId paletteId) {
    _save(state.copyWith(activePaletteId: paletteId));
  }

  void updateBootMessage(String message) {
    final trimmed = SettingsState.normalizeBootMessage(message);
    if (trimmed.isEmpty) return;
    _save(state.copyWith(bootMessage: trimmed));
  }

  void revertToDefaults() {
    _save(const SettingsState());
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    final storage = ref.watch(offlineStorageProvider);
    return SettingsNotifier(storage, now: ref.watch(wallClockProvider));
  },
);
