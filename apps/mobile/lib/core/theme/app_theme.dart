import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_palette.dart';

class AppTheme {
  /// Builds the Industrial Diagnostic Terminal [ThemeData] from the active [AppPalette].
  static ThemeData buildTerminalTheme(
    AppPalette palette, {
    bool useGoogleFontsNetwork = true,
  }) {
    TextStyle terminalStyle({
      required double fontSize,
      required Color color,
      FontWeight fontWeight = FontWeight.normal,
      double height = 1.1,
      double letterSpacing = 0.5,
    }) {
      final base = TextStyle(
        fontFamily: 'VT323',
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
      );
      if (!useGoogleFontsNetwork) return base;
      try {
        return GoogleFonts.vt323(textStyle: base);
      } catch (_) {
        return base;
      }
    }

    final textTheme = TextTheme(
      displayLarge: terminalStyle(
        fontSize: 28,
        color: palette.foreground,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: terminalStyle(
        fontSize: 22,
        color: palette.accent,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: terminalStyle(
        fontSize: 19,
        color: palette.foreground,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: terminalStyle(
        fontSize: 20,
        color: palette.foreground,
      ),
      bodyMedium: terminalStyle(
        fontSize: 17,
        color: palette.foreground,
      ),
      bodySmall: terminalStyle(
        fontSize: 14,
        color: palette.foreground,
      ),
      labelLarge: terminalStyle(
        fontSize: 18,
        color: palette.foreground,
        fontWeight: FontWeight.bold,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: palette.background,
      primaryColor: palette.foreground,
      fontFamily: 'VT323',
      textTheme: textTheme,
      colorScheme: ColorScheme.light(
        primary: palette.foreground,
        onPrimary: palette.background,
        secondary: palette.accent,
        onSecondary: palette.background,
        error: palette.emergency,
        onError: palette.background,
        surface: palette.surface,
        onSurface: palette.foreground,
      ),
      extensions: <ThemeExtension<dynamic>>[
        palette,
      ],
    );
  }
}
