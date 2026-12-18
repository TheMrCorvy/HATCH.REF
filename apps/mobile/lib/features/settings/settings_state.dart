import 'package:flutter/foundation.dart';

@immutable
class SettingsState {
  final int audioGain;
  final bool isMuted;
  final int osLuminance;
  final int refreshRateHz;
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

  Map<String, Object?> toJson() {
    return {
      'audioGain': audioGain,
      'isMuted': isMuted,
      'osLuminance': osLuminance,
      'refreshRateHz': refreshRateHz,
      'activePaletteId': activePaletteId,
      'bootMessage': bootMessage,
    };
  }

  factory SettingsState.fromJson(Map<String, Object?> json) {
    const defaults = SettingsState();
    final rate = json['refreshRateHz'];
    return defaults.copyWith(
      audioGain: _percentage(json['audioGain']),
      isMuted: json['isMuted'] == true,
      osLuminance: _percentage(json['osLuminance']),
      refreshRateHz:
          rate is num && supportedRates.contains(rate) ? rate.toInt() : null,
      activePaletteId: _readText(json['activePaletteId']),
      bootMessage: _readText(json['bootMessage']),
    );
  }
  static const supportedRates = [15, 30, 60];
  static int? _percentage(Object? value) =>
      value is num && value.isFinite ? value.clamp(0, 100).toInt() : null;
  static String? _readText(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
  static String normalizeBootMessage(String message) =>
      message.trim().toUpperCase();
}
