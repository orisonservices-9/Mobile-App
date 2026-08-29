import 'package:flutter/material.dart';

/// Centralized Color Palette and Semantic Tokens for the School App.
/// Changing values in this file propagates across all features using these tokens.
abstract final class AppColors {
  AppColors._();

  // ===========================================================================
  // 1. Brand & Role Primary Tokens
  // ===========================================================================
  /// Primary brand color (Parent accent red)
  static const Color primary = Color(0xFFC4141B);
  static const Color primaryDark = Color(0xFF9E0F15);
  static const Color primaryLight = Color(0xFFFDE8E9);

  /// Secondary brand color
  static const Color secondary = Color(0xFF1F5BB8);

  /// Role-specific accent colors
  static const Color parentAccent = primary;
  static const Color teacherAccent = Color(0xFF3157C8);
  static const Color leadershipAccent = Color(0xFF101A35);

  /// Executive palette
  static const Color midnight = Color(0xFF101A35);
  static const Color royal = Color(0xFF3157C8);
  static const Color navy = Color(0xFF10203F);

  // ===========================================================================
  // 2. Background & Surface Tokens
  // ===========================================================================
  /// App-wide scaffold background
  static const Color background = Color(0xFFF6F7F9);
  static const Color canvas = background;
  static const Color surface = Color(0xFFFAFBFE);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardBackground = card;
  static const Color backgroundGrey = Color(0xFFF1F5F9);

  // ===========================================================================
  // 3. Typography & Text Tokens
  // ===========================================================================
  /// Primary body & heading text color
  static const Color textPrimary = Color(0xFF171717);
  static const Color ink = textPrimary;

  /// Secondary & subtitle text color
  static const Color textSecondary = Color(0xFF475569);
  static const Color slate = textSecondary;
  static const Color darkSlate = Color(0xFF1E293B);
  static const Color lightSlate = Color(0xFF64748B);

  /// Muted, timestamp & caption text color
  static const Color textMuted = Color(0xFF68758A);
  static const Color muted = textMuted;

  /// Disabled / placeholder text color
  static const Color textDisabled = Color(0xFF94A3B8);

  /// Inverted text (for dark headers & colored buttons)
  static const Color textInverse = Color(0xFFFFFFFF);

  // ===========================================================================
  // 4. Border, Divider & Outline Tokens
  // ===========================================================================
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderSubtle = Color(0xFFE9E9EC);
  static const Color borderGrey = Color(0xFFE8E7EC);
  static const Color divider = Color(0xFFE2E8F0);

  // ===========================================================================
  // 5. Semantic Status Tokens
  // ===========================================================================
  static const Color success = Color(0xFF07966C);
  static const Color successLight = Color(0xFFEAF8F2);
  static const Color green = success;
  static const Color lightGreen = successLight;

  static const Color warning = Color(0xFFDA8510);
  static const Color warningLight = Color(0xFFFEF3C7);

  static const Color error = Color(0xFFC4141B);
  static const Color danger = Color(0xFFD14A45);
  static const Color errorLight = Color(0xFFFEE2E2);

  static const Color info = Color(0xFF0891B2);
  static const Color infoLight = Color(0xFFE0F2FE);

  static const Color pending = Color(0xFFEA580C);
  static const Color pendingLight = Color(0xFFFFEDD5);

  // ===========================================================================
  // 6. Accent Tokens
  // ===========================================================================
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentOrange = Color(0xFFEA580C);
  static const Color accentTeal = Color(0xFF0D9488);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentPink = Color(0xFFDB2777);
  static const Color accentIndigo = Color(0xFF4F46E5);

  // ===========================================================================
  // 7. Base Utilities
  // ===========================================================================
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
}
