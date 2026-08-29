import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

/// Centralized configuration for shimmer loading animations.
abstract final class ShimmerTheme {
  ShimmerTheme._();

  /// Consistent global animation speed (1400 ms)
  static const Duration duration = Duration(milliseconds: 1400);

  /// Light theme base color
  static const Color baseColor = Color(0xFFE2E8F0);

  /// Light theme highlight color
  static const Color highlightColor = Color(0xFFF8FAFC);

  /// Dark theme base color
  static const Color darkBaseColor = Color(0xFF1E293B);

  /// Dark theme highlight color
  static const Color darkHighlightColor = Color(0xFF334155);

  /// Helper to get appropriate base color based on brightness
  static Color getBaseColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkBaseColor : baseColor;
  }

  /// Helper to get appropriate highlight color based on brightness
  static Color getHighlightColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkHighlightColor : highlightColor;
  }
}
