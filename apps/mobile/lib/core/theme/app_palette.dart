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

  /// Default terminal colors.
  static const AppPalette classicKhaki = AppPalette(
    id: 'palette_classic_khaki',
    displayName: 'Classic Khaki (default)',
    background: Color(0xFFC5BEAA),
    surface: Color(0xFFD0C9B6),
    foreground: Color(0xFF141512),
    accent: Color(0xFFB85E2B),
    emergency: Color(0xFFB72828),
    disabled: Color(0xFF7A7669),
  );

  static const AppPalette honeyAmber = AppPalette(
    id: 'palette_amber_monitor',
    displayName: 'Honey Amber',
    background: Color(0xFFEBC58F),
    surface: Color(0xFFF5D7AB),
    foreground: Color(0xFF392019),
    accent: Color(0xFF893617),
    emergency: Color(0xFF932035),
    disabled: Color(0xFF836344),
  );

  static const AppPalette mossLcd = AppPalette(
    id: 'palette_game_boy_green',
    displayName: 'Moss LCD',
    background: Color(0xFFDDE1AE),
    surface: Color(0xFFEAECC7),
    foreground: Color(0xFF26382A),
    accent: Color(0xFF385B43),
    emergency: Color(0xFF8D2934),
    disabled: Color(0xFF68734F),
  );

  static const AppPalette frostBlue = AppPalette(
    id: 'palette_blue_terminal',
    displayName: 'Frost Blue',
    background: Color(0xFFC7DDE6),
    surface: Color(0xFFDBEEF2),
    foreground: Color(0xFF192C49),
    accent: Color(0xFF364C96),
    emergency: Color(0xFF952B4B),
    disabled: Color(0xFF627589),
  );

  static const List<AppPalette> builtInPresets = [
    classicKhaki,
    honeyAmber,
    mossLcd,
    frostBlue,
  ];

  static final _hexColor = RegExp(
    r'^(?:#|0[xX])?([a-fA-F0-9]{6}(?:[a-fA-F0-9]{2})?)$',
  );

  static Color parseHex(Object? value, Color fallback) {
    if (value is! String) return fallback;
    final digits = _hexColor.firstMatch(value)?[1];
    if (digits == null) return fallback;
    final argb = digits.length == 6 ? 'FF$digits' : digits;
    return Color(int.parse(argb, radix: 16));
  }

  factory AppPalette.fromPluginRenderData({
    required String id,
    required String displayName,
    required Map<String, Object?> renderData,
  }) {
    final background = parseHex(
      renderData['uColorLight'],
      classicKhaki.background,
    );
    return AppPalette(
      id: id,
      displayName: displayName,
      background: background,
      foreground: parseHex(renderData['uColorDark'], classicKhaki.foreground),
      surface: parseHex(renderData['surface'], background),
      accent: parseHex(renderData['accent'], classicKhaki.accent),
      emergency: parseHex(renderData['emergency'], classicKhaki.emergency),
      disabled: parseHex(renderData['disabled'], classicKhaki.disabled),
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
