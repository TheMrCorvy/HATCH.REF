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
    : super(_hydrate(_storage));

  static SettingsState _hydrate(OfflineStorageService storage) {
    final map = storage.readJsonMap(OfflineStorageService.settingsStateKey);
    if (map == null) return const SettingsState();
    return SettingsState.fromJson(map);
  }

  void _save(SettingsState preferences) {
    state = preferences;
    _storage.writeJsonMap(
      OfflineStorageService.settingsStateKey,
      state.toJson(),
    );
  }

  void triggerKeystrokeFeedback() {
    if (!state.isMuted && state.audioGain > 0) {
      SystemSound.play(SystemSoundType.click);
    }
    HapticFeedback.selectionClick();
  }

  void setAudioGain(int gain) {
    _save(state.copyWith(audioGain: gain, isMuted: gain <= 0));
  }

  void toggleMute() {
    _save(state.copyWith(isMuted: !state.isMuted));
  }

  void setRoomOffset(int offsetMs) {
    _save(state.copyWith(roomOffsetMs: offsetMs));
  }

  void selectPalette(String paletteId) {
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
