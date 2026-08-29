import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized Gradient definitions for the School App.
abstract final class AppGradients {
  AppGradients._();

  /// Primary Parent Hero Gradient
  static const LinearGradient heroParent = LinearGradient(
    colors: [AppColors.primary, Color(0xFFE52830)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Teacher Workspace Hero Gradient
  static const LinearGradient heroTeacher = LinearGradient(
    colors: [AppColors.navy, Color(0xFF244F9C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Leadership Executive Hero Gradient
  static const LinearGradient heroLeadership = LinearGradient(
    colors: [AppColors.midnight, Color(0xFF344C82)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gold Accent Gradient (for honors, highlights)
  static const LinearGradient accentGold = LinearGradient(
    colors: [Color(0xFFE5A93C), Color(0xFFF3C76F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
