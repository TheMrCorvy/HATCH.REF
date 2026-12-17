import 'package:flutter/material.dart';

/// Semantic color tokens for the Tactical 1-Bit Cyber-Specimen OS.
/// Driven dynamically by the active PALETTE customization plugin.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final String id;
  final String displayName;
  final Color background; // Maps to shader uColorLight (e.g. Khaki #C5BEAA)
  final Color surface; // Slightly lighter/alt panel fill (e.g. #D4D99C)
  final Color
      foreground; // Maps to shader uColorDark / Ink (e.g. Charcoal #141512)
  final Color accent; // Copper/Amber highlight for stat labels & active states
  final Color emergency; // Crimson red (#B72828) for critical/alert banners
  final Color disabled; // Muted ink for disabled controls

  const AppPalette({
    required this.id,
    required this.displayName,
    required this.background,
    required this.surface,
    required this.foreground,
    required this.accent,
    this.emergency = const Color(0xFFB72828),
    this.disabled = const Color(0xFF7A7669),
  });

  /// Default palette matching `Desing References/Godzila.webp` and prototype screens.
  static const AppPalette classicKhaki = AppPalette(
    id: 'palette_classic_khaki',
    displayName: 'CLASSIC_KHAKI',
    background: Color(0xFFC5BEAA),
    surface: Color(0xFFD0C9B6),
    foreground: Color(0xFF141512),
    accent: Color(0xFFB85E2B),
    emergency: Color(0xFFB72828),
    disabled: Color(0xFF7A7669),
  );

  static const AppPalette amberMonitor = AppPalette(
    id: 'palette_amber_monitor',
    displayName: 'AMBER_MONITOR',
    background: Color(0xFF1E160C),
    surface: Color(0xFF2B1F11),
    foreground: Color(0xFFFFB000),
    accent: Color(0xFFFFD066),
    emergency: Color(0xFFFF4444),
    disabled: Color(0xFF7A5810),
  );

  static const AppPalette gameBoyGreen = AppPalette(
    id: 'palette_game_boy_green',
    displayName: 'GAME_BOY_GREEN',
    background: Color(0xFF9BBC0F),
    surface: Color(0xFF8BAC0F),
    foreground: Color(0xFF0F380F),
    accent: Color(0xFF306230),
    emergency: Color(0xFF9B0F0F),
    disabled: Color(0xFF557214),
  );

  static const AppPalette blueTerminal = AppPalette(
    id: 'palette_blue_terminal',
    displayName: 'BLUE_TERMINAL',
    background: Color(0xFFB8C8D8),
    surface: Color(0xFFC8D8E8),
    foreground: Color(0xFF0E1A24),
    accent: Color(0xFF2B6CB0),
    emergency: Color(0xFFB72828),
    disabled: Color(0xFF6B7F94),
  );

  static const List<AppPalette> builtInPresets = [
    classicKhaki,
    amberMonitor,
    gameBoyGreen,
    blueTerminal,
  ];

  /// Parses hex strings like `#C5BEAA` or `0xFFC5BEAA` into a Flutter [Color].
  static Color parseHex(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    final cleaned =
        hex.replaceAll('#', '').replaceAll('0x', '').replaceAll('0X', '');
    final buffer = StringBuffer();
    if (cleaned.length == 6) buffer.write('FF');
    buffer.write(cleaned);
    final parsed = int.tryParse(buffer.toString(), radix: 16);
    return parsed != null ? Color(parsed) : fallback;
  }

  /// Constructs an [AppPalette] dynamically from a `PALETTE` CustomizationPluginConfig's `renderData`.
  factory AppPalette.fromPluginRenderData({
    required String id,
    required String displayName,
    required Map<String, dynamic> renderData,
  }) {
    final bg =
        parseHex(renderData['uColorLight'] as String?, classicKhaki.background);
    final fg =
        parseHex(renderData['uColorDark'] as String?, classicKhaki.foreground);
    final surf = parseHex(renderData['surface'] as String?, bg);
    final acc = parseHex(renderData['accent'] as String?, classicKhaki.accent);
    final emg =
        parseHex(renderData['emergency'] as String?, classicKhaki.emergency);

    return AppPalette(
      id: id,
      displayName: displayName,
      background: bg,
      surface: surf,
      foreground: fg,
      accent: acc,
      emergency: emg,
    );
  }

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? AppPalette.classicKhaki;
  }

  @override
  AppPalette copyWith({
    String? id,
    String? displayName,
    Color? background,
    Color? surface,
    Color? foreground,
    Color? accent,
    Color? emergency,
    Color? disabled,
  }) {
    return AppPalette(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      foreground: foreground ?? this.foreground,
      accent: accent ?? this.accent,
      emergency: emergency ?? this.emergency,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      id: t < 0.5 ? id : other.id,
      displayName: t < 0.5 ? displayName : other.displayName,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      emergency: Color.lerp(emergency, other.emergency, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
    );
  }
}
