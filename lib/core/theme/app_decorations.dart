import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_gradients.dart';
import 'app_shadows.dart';

/// Centralized BoxDecorations and Container Styles for the School App.
abstract final class AppDecorations {
  AppDecorations._();

  /// Standard Outlined Card Decoration
  static final BoxDecoration card = BoxDecoration(
    color: AppColors.card,
    borderRadius: AppDimensions.borderRadiusLg,
    border: Border.all(color: AppColors.border),
  );

  /// Elevated Card Decoration
  static final BoxDecoration cardElevated = BoxDecoration(
    color: AppColors.card,
    borderRadius: AppDimensions.borderRadiusLg,
    boxShadow: AppShadows.card,
  );

  /// Parent Hero Banner Decoration
  static final BoxDecoration heroParent = BoxDecoration(
    gradient: AppGradients.heroParent,
    borderRadius: AppDimensions.borderRadiusXl,
    boxShadow: AppShadows.hero,
  );

  /// Teacher Workspace Hero Banner Decoration
  static final BoxDecoration heroTeacher = BoxDecoration(
    gradient: AppGradients.heroTeacher,
    borderRadius: AppDimensions.borderRadiusXl,
    boxShadow: AppShadows.hero,
  );

  /// Leadership Executive Hero Banner Decoration
  static final BoxDecoration heroLeadership = BoxDecoration(
    gradient: AppGradients.heroLeadership,
    borderRadius: AppDimensions.borderRadiusXl,
    boxShadow: AppShadows.hero,
  );

  /// Status Pill Helper Decoration
  static BoxDecoration statusPill(Color color) => BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: AppDimensions.borderRadiusFull,
      );
}
