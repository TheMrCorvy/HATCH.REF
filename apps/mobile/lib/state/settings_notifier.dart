import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'offline_storage_service.dart';

final offlineStorageProvider = Provider<OfflineStorageService>((ref) {
  return OfflineStorageService();
});

@immutable
class SettingsState {
  final int audioGain; // 0 - 100
  final bool isMuted;
  final int osLuminance; // 0 - 100 (50 = 0.0 shader bias)
  final int refreshRateHz; // 15 | 30 | 60
  final String activePaletteId;
  final String bootMessage;

  const SettingsState({
    this.audioGain = 75,
    this.isMuted = false,
    this.osLuminance = 50,
    this.refreshRateHz = 60,
    this.activePaletteId = 'palette_classic_khaki',
    this.bootMessage =
        'INITIALIZING VIRTUAL HABITAT... TITAN SPECIMEN OBSERVED.',
  });

  /// Maps `osLuminance` (0..100) to `uLuminanceBias` (-0.30..+0.30), where 50 -> 0.0.
  double get shaderLuminanceBias => ((osLuminance - 50) / 50.0) * 0.30;

  SettingsState copyWith({
    int? audioGain,
    bool? isMuted,
    int? osLuminance,
    int? refreshRateHz,
    String? activePaletteId,
    String? bootMessage,
  }) {
    return SettingsState(
      audioGain: (audioGain ?? this.audioGain).clamp(0, 100),
      isMuted: isMuted ?? this.isMuted,
      osLuminance: (osLuminance ?? this.osLuminance).clamp(0, 100),
      refreshRateHz: refreshRateHz ?? this.refreshRateHz,
      activePaletteId: activePaletteId ?? this.activePaletteId,
      bootMessage: bootMessage ?? this.bootMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'audioGain': audioGain,
      'isMuted': isMuted,
      'osLuminance': osLuminance,
      'refreshRateHz': refreshRateHz,
      'activePaletteId': activePaletteId,
      'bootMessage': bootMessage,
    };
  }

  factory SettingsState.fromJson(Map<String, dynamic> json) {
    return SettingsState(
      audioGain: ((json['audioGain'] as num?)?.toInt() ?? 75).clamp(0, 100),
      isMuted: json['isMuted'] == true,
      osLuminance: ((json['osLuminance'] as num?)?.toInt() ?? 50).clamp(0, 100),
      refreshRateHz: (json['refreshRateHz'] as num?)?.toInt() ?? 60,
      activePaletteId:
          (json['activePaletteId'] as String?) ?? 'palette_classic_khaki',
      bootMessage: (json['bootMessage'] as String?) ??
          'INITIALIZING VIRTUAL HABITAT... TITAN SPECIMEN OBSERVED.',
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final OfflineStorageService _storage;

  SettingsNotifier(this._storage) : super(_hydrate(_storage));

  static SettingsState _hydrate(OfflineStorageService storage) {
    final map = storage.readJsonMap(OfflineStorageService.settingsStateKey);
    if (map == null) return const SettingsState();
    return SettingsState.fromJson(map);
  }

  void _persist() {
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
    state = state.copyWith(audioGain: gain, isMuted: gain <= 0);
    _persist();
  }

  void toggleMute() {
    state = state.copyWith(isMuted: !state.isMuted);
    _persist();
  }

  void setOsLuminance(int luminance) {
    state = state.copyWith(osLuminance: luminance);
    _persist();
  }

  void cycleRefreshRate({required bool faster}) {
    const rates = [15, 30, 60];
    final currentIdx = rates.indexOf(state.refreshRateHz);
    final safeIdx = currentIdx == -1 ? 2 : currentIdx;
    final nextIdx = faster
        ? (safeIdx + 1).clamp(0, rates.length - 1)
        : (safeIdx - 1).clamp(0, rates.length - 1);
    state = state.copyWith(refreshRateHz: rates[nextIdx]);
    _persist();
  }

  void selectPalette(String paletteId) {
    state = state.copyWith(activePaletteId: paletteId);
    _persist();
  }

  void updateBootMessage(String message) {
    final trimmed = message.trim().toUpperCase();
    if (trimmed.isEmpty) return;
    state = state.copyWith(bootMessage: trimmed);
    _persist();
  }

  void revertToDefaults() {
    state = const SettingsState();
    _persist();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final storage = ref.watch(offlineStorageProvider);
  return SettingsNotifier(storage);
});
