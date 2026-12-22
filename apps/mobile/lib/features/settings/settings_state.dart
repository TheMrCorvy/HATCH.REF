import '../../models/identifiers.dart';
import 'package:flutter/foundation.dart';
import '../../models/boot_message.dart';

extension type RoomOffset._(int milliseconds) {
  factory RoomOffset(int ms) {
    RangeError.checkValueInInterval(ms, 0, Duration.millisecondsPerDay - 1);
    return RoomOffset._(ms);
  }
}

@immutable
class SettingsState {
  final int audioGain;
  final bool isMuted;
  final RoomOffset? roomOffsetMs;
  final PaletteId activePaletteId;
  final String bootMessage;

  const SettingsState({
    this.audioGain = 75,
    this.isMuted = false,
    this.roomOffsetMs,
    this.activePaletteId = const PaletteId('palette_classic_khaki'),
    this.bootMessage = defaultBootMessage,
  });

  SettingsState copyWith({
    int? audioGain,
    bool? isMuted,
    RoomOffset? roomOffsetMs,
    PaletteId? activePaletteId,
    String? bootMessage,
  }) {
    return SettingsState(
      audioGain: (audioGain ?? this.audioGain).clamp(0, 100),
      isMuted: isMuted ?? this.isMuted,
      roomOffsetMs: roomOffsetMs ?? this.roomOffsetMs,
      activePaletteId: activePaletteId ?? this.activePaletteId,
      bootMessage: bootMessage ?? this.bootMessage,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'audioGain': audioGain,
      'isMuted': isMuted,
      if (roomOffsetMs != null) 'roomOffsetMs': roomOffsetMs!.milliseconds,
      'activePaletteId': activePaletteId.value,
      'bootMessage': bootMessage,
    };
  }

  factory SettingsState.fromJson(Map<String, Object?> json) {
    const defaults = SettingsState();
    final offset = json['roomOffsetMs'];
    return defaults.copyWith(
      audioGain: _percentage(json['audioGain']),
      isMuted: json['isMuted'] == true,
      roomOffsetMs:
          offset is int && offset >= 0 && offset < Duration.millisecondsPerDay
              ? RoomOffset(offset)
              : null,
      activePaletteId: PaletteId(
        _readText(json['activePaletteId']) ?? defaults.activePaletteId.value,
      ),
      bootMessage: normalizeGreeting(
        _readText(json['bootMessage']) ?? defaultBootMessage,
      ),
    );
  }

  static int? _percentage(Object? value) =>
      value is num && value.isFinite ? value.clamp(0, 100).toInt() : null;
  static String? _readText(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
  static String normalizeBootMessage(String message) => message.trim();
}
