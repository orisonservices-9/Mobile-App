import 'package:flutter/material.dart';

/// Centralized Spacing, Inset, Radius, and Dimension Tokens for the School App.
abstract final class AppDimensions {
  AppDimensions._();

  // ===========================================================================
  // 1. Spacing & Inset Tokens
  // ===========================================================================
  static const double spacingXxs = 4.0;
  static const double spacingXs = 6.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 20.0;
  static const double spacingXxl = 24.0;
  static const double spacingXxxl = 32.0;

  // Screen Padding
  static const double screenHorizontal = 16.0;
  static const double screenVertical = 16.0;
  static const EdgeInsets paddingScreen = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
    vertical: screenVertical,
  );

  // Common Insets
  static const EdgeInsets paddingCard = EdgeInsets.all(spacingLg);
  static const EdgeInsets paddingCardSm = EdgeInsets.all(spacingMd);

  // ===========================================================================
  // 2. Radius Tokens
  // ===========================================================================
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusXxl = 24.0;
  static const double radiusFull = 999.0;

  // BorderRadius Helpers
  static const BorderRadius borderRadiusXs =
      BorderRadius.all(Radius.circular(radiusXs));
  static const BorderRadius borderRadiusSm =
      BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius borderRadiusMd =
      BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius borderRadiusLg =
      BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius borderRadiusXl =
      BorderRadius.all(Radius.circular(radiusXl));
  static const BorderRadius borderRadiusXxl =
      BorderRadius.all(Radius.circular(radiusXxl));
  static const BorderRadius borderRadiusFull =
      BorderRadius.all(Radius.circular(radiusFull));

  // ===========================================================================
  // 3. Icon Sizes
  // ===========================================================================
  static const double iconXs = 14.0;
  static const double iconSm = 16.0;
  static const double iconMd = 20.0;
  static const double iconLg = 24.0;
  static const double iconXl = 28.0;
  static const double iconXxl = 32.0;
  static const double iconHero = 48.0;

  // ===========================================================================
  // 4. Component Heights
  // ===========================================================================
  static const double buttonHeight = 48.0;
  static const double buttonHeightLg = 52.0;
  static const double inputHeight = 52.0;
  static const double appBarHeight = 56.0;
}
