import '../features/settings/settings_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'offline_storage_service.dart';
export '../features/settings/settings_state.dart';

final offlineStorageProvider = Provider<OfflineStorageService>((ref) {
  return OfflineStorageService();
});

class SettingsNotifier extends StateNotifier<SettingsState> {
  final OfflineStorageService _storage;

  SettingsNotifier(this._storage) : super(_hydrate(_storage));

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

  void setOsLuminance(int luminance) {
    _save(state.copyWith(osLuminance: luminance));
  }

  void cycleRefreshRate({required bool faster}) {
    const rates = SettingsState.supportedRates;
    final currentIdx = rates.indexOf(state.refreshRateHz);
    final safeIdx = currentIdx == -1 ? rates.length - 1 : currentIdx;
    final nextIdx = faster
        ? (safeIdx + 1).clamp(0, rates.length - 1)
        : (safeIdx - 1).clamp(0, rates.length - 1);
    _save(state.copyWith(refreshRateHz: rates[nextIdx]));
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

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final storage = ref.watch(offlineStorageProvider);
  return SettingsNotifier(storage);
});
