import 'package:flutter/material.dart';

/// CareSync palette — the five agreed brand colours, plus derived tints.
///
/// Brand:
///  * Deep navy   #172C40 — header, primary buttons, navigation icons
///  * Ice blue    #E7F0FA — main background, secondary surfaces
///  * Pure white  #FFFFFF — cards, modals, input fields
///  * Periwinkle  #DCE9F8 — selected tabs, icon backgrounds, highlights
///  * Medical teal#5B9C94 — medication taken, success, health indicators
class CareSyncColors {
  const CareSyncColors._();

  // --- Brand colours ---
  static const Color navy = Color(0xFF172C40);
  static const Color ice = Color(0xFFE7F0FA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color periwinkle = Color(0xFFDCE9F8);
  static const Color teal = Color(0xFF5B9C94);

  // --- Semantic aliases used throughout the app ---
  /// Primary text, headers, primary buttons and navigation icons.
  static const Color ink = navy;

  /// Secondary text: a muted navy-grey that stays readable on ice/white.
  static const Color inkMuted = Color(0xFF5B6B80);

  /// Cards, modals and input fields.
  static const Color surface = white;

  /// Main background.
  static const Color background = ice;

  /// Selected tabs, icon backgrounds and subtle highlights.
  static const Color pale = periwinkle;
  static const Color accentSoft = periwinkle;
  static const Color accentPale = Color(0xFFEEF5FC);

  /// Health / success accent and its lighter companion.
  static const Color accent = teal;
  static const Color accentMuted = Color(0xFF8FBDB6);
  static const Color success = teal;

  /// Derived navy tints for depth on dark surfaces.
  static const Color inkDeep = Color(0xFF223A52);
  static const Color inkFaint = Color(0xFF8095A8);

  /// End of the soft white -> ice card gradient used by featured cards.
  static const Color surfaceGradientEnd = Color(0xFFF7FAFE);

  /// Navy-derived gradients for dark headers, action buttons and dose badge.
  static const Color headerDarkStart = Color(0xFF0E1F2E);
  static const Color headerDarkMid = navy;
  static const Color headerDarkEnd = Color(0xFF24445E);

  static const Color actionStart = Color(0xFF24435D);
  static const Color actionEnd = navy;

  static const Color badgeStart = Color(0xFF2A4A66);
  static const Color badgeEnd = navy;

  /// Emergency highlight: the loudest element uses navy, not a new colour.
  static const Color critical = navy;
}
