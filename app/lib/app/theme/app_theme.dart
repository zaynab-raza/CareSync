import 'package:flutter/material.dart';

import 'colors.dart';

/// CareSync spacing scale.
class CareSyncSpacing {
  const CareSyncSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 18; // the "breathing room" gap used between sections
  static const double page = 20; // horizontal page padding (Penpot used 20)
}

/// CareSync corner radii (Penpot used ~16-20 on cards).
class CareSyncRadius {
  const CareSyncRadius._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double pill = 999;
}

class CareSyncTheme {
  const CareSyncTheme._();

  static const String _bodyFont = 'InterTight';
  static const String _displayFont = 'Manrope';

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: CareSyncColors.ink,
      onPrimary: CareSyncColors.surface,
      secondary: CareSyncColors.accent,
      onSecondary: CareSyncColors.ink,
      surface: CareSyncColors.surface,
      onSurface: CareSyncColors.ink,
      background: CareSyncColors.background,
      onBackground: CareSyncColors.ink,
      error: CareSyncColors.critical,
    );

    const textTheme = TextTheme(
      // Manrope for display/titles.
      displayLarge: TextStyle(fontFamily: _displayFont, fontWeight: FontWeight.w800, fontSize: 28, color: CareSyncColors.ink),
      titleLarge: TextStyle(fontFamily: _displayFont, fontWeight: FontWeight.w800, fontSize: 20, color: CareSyncColors.ink),
      titleMedium: TextStyle(fontFamily: _displayFont, fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink),
      // Inter Tight for body.
      bodyLarge: TextStyle(fontFamily: _bodyFont, fontWeight: FontWeight.w400, fontSize: 12.5, color: CareSyncColors.ink),
      bodyMedium: TextStyle(fontFamily: _bodyFont, fontWeight: FontWeight.w400, fontSize: 11, color: CareSyncColors.inkMuted),
      bodySmall: TextStyle(fontFamily: _bodyFont, fontWeight: FontWeight.w400, fontSize: 9.5, color: CareSyncColors.inkMuted),
      labelLarge: TextStyle(fontFamily: _bodyFont, fontWeight: FontWeight.w600, fontSize: 10.5, color: CareSyncColors.ink),
      labelMedium: TextStyle(fontFamily: _bodyFont, fontWeight: FontWeight.w600, fontSize: 10, color: CareSyncColors.inkMuted),
      labelSmall: TextStyle(fontFamily: _bodyFont, fontWeight: FontWeight.w700, fontSize: 8.5, color: CareSyncColors.accent),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: CareSyncColors.background,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: CareSyncColors.ink,
        foregroundColor: CareSyncColors.surface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: CareSyncColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CareSyncRadius.lg)),
      ),
    );
  }
}
