import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'font_helper.dart';

/// Centralized Font Weights for the School App.
abstract final class AppFontWeights {
  AppFontWeights._();

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;
}

/// Centralized Font Size Tokens based on the current application values.
/// Preserves exact integer and fractional sizes without artificial rounding.
abstract final class AppFontSizes {
  AppFontSizes._();

  static const double size7 = 7.0;
  static const double size7_5 = 7.5;
  static const double size8 = 8.0;
  static const double size8_5 = 8.5;
  static const double size9 = 9.0;
  static const double size9_5 = 9.5;
  static const double size10 = 10.0;
  static const double size10_5 = 10.5;
  static const double size11 = 11.0;
  static const double size11_5 = 11.5;
  static const double size12 = 12.0;
  static const double size12_5 = 12.5;
  static const double size13 = 13.0;
  static const double size13_5 = 13.5;
  static const double size14 = 14.0;
  static const double size15 = 15.0;
  static const double size16 = 16.0;
  static const double size16_5 = 16.5;
  static const double size17 = 17.0;
  static const double size18 = 18.0;
  static const double size19 = 19.0;
  static const double size20 = 20.0;
  static const double size21 = 21.0;
  static const double size22 = 22.0;
  static const double size23 = 23.0;
  static const double size24 = 24.0;
  static const double size25 = 25.0;
  static const double size27 = 27.0;
  static const double size28 = 28.0;
  static const double size30 = 30.0;
  static const double size32 = 32.0;
  static const double size34 = 34.0;
  static const double size36 = 36.0;

  // Semantic aliases for backwards compatibility
  static const double xxs = size9;
  static const double xs = size10;
  static const double sm = size11;
  static const double caption = size12;
  static const double body = size13;
  static const double md = size14;
  static const double subhead = size15;
  static const double lg = size16;
  static const double title = size17;
  static const double xl = size18;
  static const double xxl = size20;
  static const double h3 = size22;
  static const double h2 = size24;
  static const double h1 = size28;
  static const double display = size32;
}

/// Centralized Typography System for the School App.
/// Changing [fontFamily] or standard text styles here updates the entire app.
abstract final class AppTextStyles {
  AppTextStyles._();

  /// The global font family, driven directly by [FontHelper.current].
  static String get fontFamily => FontHelper.current;
  static String get fontName => fontFamily; // Backwards compatible alias

  // ===========================================================================
  // Headings & Displays
  // ===========================================================================
  static TextStyle get displayLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.display,
        fontWeight: AppFontWeights.black,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.15,
      );

  static TextStyle get heading1 => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.h1,
        fontWeight: AppFontWeights.bold,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle get heading2 => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.h2,
        fontWeight: AppFontWeights.bold,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
        height: 1.25,
      );

  static TextStyle get heading3 => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.h3,
        fontWeight: AppFontWeights.bold,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  // ===========================================================================
  // Titles
  // ===========================================================================
  static TextStyle get titleLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.xxl,
        fontWeight: AppFontWeights.semiBold,
        color: AppColors.textPrimary,
      );

  static TextStyle get titleMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.xl,
        fontWeight: AppFontWeights.semiBold,
        color: AppColors.textPrimary,
      );

  static TextStyle get titleSmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.title,
        fontWeight: AppFontWeights.semiBold,
        color: AppColors.textPrimary,
      );

  // ===========================================================================
  // Body text
  // ===========================================================================
  static TextStyle get bodyLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.lg,
        fontWeight: AppFontWeights.regular,
        color: AppColors.textPrimary,
        height: 1.4,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.md,
        fontWeight: AppFontWeights.regular,
        color: AppColors.textPrimary,
        height: 1.4,
      );

  static TextStyle get bodySmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.body,
        fontWeight: AppFontWeights.regular,
        color: AppColors.textSecondary,
        height: 1.35,
      );

  // ===========================================================================
  // Labels & Subtitles
  // ===========================================================================
  static TextStyle get labelLarge => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.caption,
        fontWeight: AppFontWeights.medium,
        color: AppColors.textSecondary,
      );

  static TextStyle get labelMedium => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.sm,
        fontWeight: AppFontWeights.medium,
        color: AppColors.textSecondary,
      );

  static TextStyle get labelSmall => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.xs,
        fontWeight: AppFontWeights.medium,
        color: AppColors.textMuted,
      );

  // ===========================================================================
  // Component-specific styles
  // ===========================================================================
  static TextStyle get button => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.md,
        fontWeight: AppFontWeights.bold,
        letterSpacing: 0.2,
      );

  static TextStyle get caption => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.caption,
        fontWeight: AppFontWeights.regular,
        color: AppColors.textMuted,
      );

  static TextStyle get eyebrow => TextStyle(
        fontFamily: fontFamily,
        fontSize: AppFontSizes.xxs,
        fontWeight: AppFontWeights.bold,
        letterSpacing: 0.8,
        color: AppColors.primary,
      );
}
