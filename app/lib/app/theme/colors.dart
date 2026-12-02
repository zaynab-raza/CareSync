import 'package:flutter/material.dart';

/// CareSync palette — extracted from the Penpot file (most-used colors).
class CareSyncColors {
  const CareSyncColors._();

  /// Primary ink / text (#1a2e44, 393 uses in Penpot).
  static const Color ink = Color(0xFF1A2E44);

  /// Secondary text (#5b6b80, 144 uses).
  static const Color inkMuted = Color(0xFF5B6B80);

  /// Solid white surface (#ffffff).
  static const Color surface = Color(0xFFFFFFFF);

  /// End of the soft white -> #f7fafe card gradient used by Penpot's
  /// featured cards (dose hero, today's schedule).
  static const Color surfaceGradientEnd = Color(0xFFF7FAFE);

  /// App background, pale blue (#dce8f7).
  static const Color background = Color(0xFFDCE8F7);

  /// Soft blue chip/surface (#e1edfe).
  static const Color pale = Color(0xFFE1EDFE);

  /// Light blue accent (#c9ddf4 / #d3e5fa).
  static const Color accentSoft = Color(0xFFC9DDF4);
  static const Color accentPale = Color(0xFFD3E5FA);

  /// Muted accent (#9fb8d4 / #afc6de).
  static const Color accent = Color(0xFF9FB8D4);
  static const Color accentMuted = Color(0xFFAFC6DE);

  /// Deep accent (#233a52 / #7f8fa3).
  static const Color inkDeep = Color(0xFF233A52);
  static const Color inkFaint = Color(0xFF7F8FA3);

  /// Home header gradient (#0f2133 -> #1a2e44 -> #24405c in Penpot).
  static const Color headerDarkStart = Color(0xFF0F2133);
  static const Color headerDarkMid = Color(0xFF1A2E44);
  static const Color headerDarkEnd = Color(0xFF24405C);

  /// Dark circular action buttons (#26405a -> #152737 in Penpot).
  static const Color actionStart = Color(0xFF26405A);
  static const Color actionEnd = Color(0xFF152737);

  /// Home dose badge (#2a4664 -> #16293c in Penpot).
  static const Color badgeStart = Color(0xFF2A4664);
  static const Color badgeEnd = Color(0xFF16293C);

  /// Critical / emergency highlight (used for severe allergy on Penpot).
  static const Color critical = Color(0xFF1A2E44); // replace with a red once a token exists
}
