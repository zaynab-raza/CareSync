import 'package:flutter/material.dart';

import 'colors.dart';

/// Spacing scale derived from the Penpot file's repeated gaps/paddings.
class CareSyncSpacing {
  const CareSyncSpacing._();

  static const double hairline = 2;
  static const double xs = 4;
  static const double tight = 5;
  static const double sm = 8;
  static const double md = 12;
  static const double comfortable = 14;
  static const double lg = 16;
  static const double section = 18; // most common section gap
  static const double xl = 20;
  static const double xxl = 24;
  static const double page = 20; // horizontal page padding
}

/// Corner radii from the Penpot file (999 = pill, used 110 times).
class CareSyncRadius {
  const CareSyncRadius._();

  static const double sm = 10;
  static const double md = 12;
  static const double lg = 18;
  static const double card = 20;
  static const double raised = 22;
  static const double nav = 26;
  static const double hero = 28;
  static const double pill = 999;
}

/// Shadows measured from Penpot. All use the navy ink tint (#1A2E44).
class CareSyncShadow {
  const CareSyncShadow._();

  /// Most common: dy 4, blur 14, opacity .06 (58 uses).
  static const List<BoxShadow> standard = [
    BoxShadow(color: Color(0x0F1A2E44), blurRadius: 14, offset: Offset(0, 4)),
  ];

  /// Featured cards: dy 6, blur 20, opacity .08.
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x141A2E44), blurRadius: 20, offset: Offset(0, 6)),
  ];

  /// Home dose hero: dy 10, blur 28, opacity .14.
  static const List<BoxShadow> hero = [
    BoxShadow(color: Color(0x241A2E44), blurRadius: 28, offset: Offset(0, 10)),
  ];

  /// Floating bottom nav: dy 5, blur 12, opacity .2.
  static const List<BoxShadow> nav = [
    BoxShadow(color: Color(0x331A2E44), blurRadius: 12, offset: Offset(0, 5)),
  ];
}

/// Gradients measured from Penpot.
class CareSyncGradients {
  const CareSyncGradients._();

  /// Primary dark action button (#26405a -> #152737).
  static const LinearGradient darkAction = LinearGradient(
    colors: [CareSyncColors.actionStart, CareSyncColors.actionEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Featured card surface (#ffffff -> #f7fafe).
  static const LinearGradient heroSurface = LinearGradient(
    colors: [CareSyncColors.surface, CareSyncColors.surfaceGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Home header (#0f2133 -> #1a2e44 -> #24405c).
  static const LinearGradient darkHeader = LinearGradient(
    colors: [
      CareSyncColors.headerDarkStart,
      CareSyncColors.headerDarkMid,
      CareSyncColors.headerDarkEnd,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Dose progress badge (#2a4664 -> #16293c).
  static const LinearGradient doseBadge = LinearGradient(
    colors: [CareSyncColors.badgeStart, CareSyncColors.badgeEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Text styles from the most frequent Penpot text combinations.
/// Manrope is display/headings; Inter Tight is body/UI.
class CareSyncTypography {
  const CareSyncTypography._();

  static const String bodyFont = 'InterTight';
  static const String displayFont = 'Manrope';

  // Display / headings (Manrope).
  static const TextStyle display = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w800, fontSize: 28, color: CareSyncColors.ink,
  );
  static const TextStyle titleLarge = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w800, fontSize: 20, color: CareSyncColors.ink,
  );
  static const TextStyle titleMedium = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink,
  );
  static const TextStyle titleSmall = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink,
  );
  static const TextStyle button = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.surface,
  );
  static const TextStyle navLabel = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w500, fontSize: 9.5, color: CareSyncColors.inkMuted,
  );
  static const TextStyle navLabelActive = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 9.5, color: CareSyncColors.ink,
  );

  // Body / UI (Inter Tight).
  static const TextStyle body = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w400, fontSize: 9.5, color: CareSyncColors.inkMuted,
  );
  static const TextStyle label = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w600, fontSize: 12, color: CareSyncColors.ink,
  );
  static const TextStyle labelSmall = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w600, fontSize: 10.5, color: CareSyncColors.inkMuted,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w500, fontSize: 9.5, color: CareSyncColors.inkMuted,
  );
  static const TextStyle chip = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w600, fontSize: 10.5, color: CareSyncColors.inkMuted,
  );
  static const TextStyle eyebrow = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w700, fontSize: 8.5, color: CareSyncColors.accent,
  );

  // On dark surfaces.
  static const TextStyle displayOnDark = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w800, fontSize: 28, color: CareSyncColors.surface,
  );
  static const TextStyle brandOnDark = TextStyle(
    fontFamily: displayFont, fontWeight: FontWeight.w800, fontSize: 19, color: CareSyncColors.surface,
  );
  static const TextStyle eyebrowOnDark = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w700, fontSize: 8.5, color: CareSyncColors.accent,
  );
  static const TextStyle hintOnDark = TextStyle(
    fontFamily: bodyFont, fontWeight: FontWeight.w400, fontSize: 12.5, color: CareSyncColors.inkFaint,
  );
}

class CareSyncTheme {
  const CareSyncTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: CareSyncColors.ink,
      onPrimary: CareSyncColors.surface,
      secondary: CareSyncColors.accent,
      onSecondary: CareSyncColors.ink,
      surface: CareSyncColors.surface,
      onSurface: CareSyncColors.ink,
      background: CareSyncColors.pale,
      onBackground: CareSyncColors.ink,
      error: CareSyncColors.critical,
    );

    const textTheme = TextTheme(
      displayLarge: CareSyncTypography.display,
      titleLarge: CareSyncTypography.titleLarge,
      titleMedium: CareSyncTypography.titleMedium,
      titleSmall: CareSyncTypography.titleSmall,
      bodyLarge: CareSyncTypography.label,
      bodyMedium: CareSyncTypography.body,
      bodySmall: CareSyncTypography.caption,
      labelLarge: CareSyncTypography.button,
      labelMedium: CareSyncTypography.labelSmall,
      labelSmall: CareSyncTypography.eyebrow,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      // Penpot screen boards are filled #e1edfe.
      scaffoldBackgroundColor: CareSyncColors.pale,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: CareSyncColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CareSyncRadius.card),
        ),
      ),
    );
  }
}
