import 'package:flutter/material.dart';
import 'app_text_styles.dart';
import 'font_helper.dart';

/// Centralized Singleton TextStyleHelper.
/// Provides standardized typography getters using [FontHelper.current] (Plus Jakarta Sans).
///
/// Usage:
/// ```dart
/// TextStyleHelper.instance.body14RegularPlusJakartaSans
/// TextStyleHelper.instance.title18BoldPlusJakartaSans
/// TextStyleHelper.instance.body14RegularPlusJakartaSans.copyWith(color: AppColors.primary)
/// ```
class TextStyleHelper {
  static final TextStyleHelper _instance = TextStyleHelper._internal();

  factory TextStyleHelper() => _instance;

  TextStyleHelper._internal();

  static TextStyleHelper get instance => _instance;

  // ===========================================================================
  // PLUS JAKARTA SANS TYPOGRAPHY GETTERS (DRIVEN BY FontHelper.current)
  // WITH BACKWARDS-COMPATIBLE ALIASES
  // ===========================================================================

  TextStyle get body7ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size7,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body7ExtraBoldInter => body7ExtraBoldPlusJakartaSans;

  TextStyle get label7ExtraBoldPlusJakartaSans => body7ExtraBoldPlusJakartaSans;

  TextStyle get label7ExtraBoldInter => body7ExtraBoldPlusJakartaSans;

  TextStyle get body7BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size7,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body7BlackInter => body7BlackPlusJakartaSans;

  TextStyle get label7BlackPlusJakartaSans => body7BlackPlusJakartaSans;

  TextStyle get label7BlackInter => body7BlackPlusJakartaSans;

  TextStyle get body7_5RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size7_5,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body7_5RegularInter => body7_5RegularPlusJakartaSans;

  TextStyle get label7_5RegularPlusJakartaSans => body7_5RegularPlusJakartaSans;

  TextStyle get label7_5RegularInter => body7_5RegularPlusJakartaSans;

  TextStyle get body7_5ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size7_5,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body7_5ExtraBoldInter => body7_5ExtraBoldPlusJakartaSans;

  TextStyle get label7_5ExtraBoldPlusJakartaSans => body7_5ExtraBoldPlusJakartaSans;

  TextStyle get label7_5ExtraBoldInter => body7_5ExtraBoldPlusJakartaSans;

  TextStyle get body7_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size7_5,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body7_5BlackInter => body7_5BlackPlusJakartaSans;

  TextStyle get label7_5BlackPlusJakartaSans => body7_5BlackPlusJakartaSans;

  TextStyle get label7_5BlackInter => body7_5BlackPlusJakartaSans;

  TextStyle get body8RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size8,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body8RegularInter => body8RegularPlusJakartaSans;

  TextStyle get label8RegularPlusJakartaSans => body8RegularPlusJakartaSans;

  TextStyle get label8RegularInter => body8RegularPlusJakartaSans;

  TextStyle get body8BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size8,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body8BoldInter => body8BoldPlusJakartaSans;

  TextStyle get label8BoldPlusJakartaSans => body8BoldPlusJakartaSans;

  TextStyle get label8BoldInter => body8BoldPlusJakartaSans;

  TextStyle get body8ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size8,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body8ExtraBoldInter => body8ExtraBoldPlusJakartaSans;

  TextStyle get label8ExtraBoldPlusJakartaSans => body8ExtraBoldPlusJakartaSans;

  TextStyle get label8ExtraBoldInter => body8ExtraBoldPlusJakartaSans;

  TextStyle get body8BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size8,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body8BlackInter => body8BlackPlusJakartaSans;

  TextStyle get label8BlackPlusJakartaSans => body8BlackPlusJakartaSans;

  TextStyle get label8BlackInter => body8BlackPlusJakartaSans;

  TextStyle get body8_5RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size8_5,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body8_5RegularInter => body8_5RegularPlusJakartaSans;

  TextStyle get label8_5RegularPlusJakartaSans => body8_5RegularPlusJakartaSans;

  TextStyle get label8_5RegularInter => body8_5RegularPlusJakartaSans;

  TextStyle get body8_5ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size8_5,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body8_5ExtraBoldInter => body8_5ExtraBoldPlusJakartaSans;

  TextStyle get label8_5ExtraBoldPlusJakartaSans => body8_5ExtraBoldPlusJakartaSans;

  TextStyle get label8_5ExtraBoldInter => body8_5ExtraBoldPlusJakartaSans;

  TextStyle get body8_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size8_5,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body8_5BlackInter => body8_5BlackPlusJakartaSans;

  TextStyle get label8_5BlackPlusJakartaSans => body8_5BlackPlusJakartaSans;

  TextStyle get label8_5BlackInter => body8_5BlackPlusJakartaSans;

  TextStyle get body9RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body9RegularInter => body9RegularPlusJakartaSans;

  TextStyle get label9RegularPlusJakartaSans => body9RegularPlusJakartaSans;

  TextStyle get label9RegularInter => body9RegularPlusJakartaSans;

  TextStyle get body9BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body9BoldInter => body9BoldPlusJakartaSans;

  TextStyle get label9BoldPlusJakartaSans => body9BoldPlusJakartaSans;

  TextStyle get label9BoldInter => body9BoldPlusJakartaSans;

  TextStyle get body9ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body9ExtraBoldInter => body9ExtraBoldPlusJakartaSans;

  TextStyle get label9ExtraBoldPlusJakartaSans => body9ExtraBoldPlusJakartaSans;

  TextStyle get label9ExtraBoldInter => body9ExtraBoldPlusJakartaSans;

  TextStyle get body9BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body9BlackInter => body9BlackPlusJakartaSans;

  TextStyle get label9BlackPlusJakartaSans => body9BlackPlusJakartaSans;

  TextStyle get label9BlackInter => body9BlackPlusJakartaSans;

  TextStyle get body9_5RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9_5,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body9_5RegularInter => body9_5RegularPlusJakartaSans;

  TextStyle get label9_5RegularPlusJakartaSans => body9_5RegularPlusJakartaSans;

  TextStyle get label9_5RegularInter => body9_5RegularPlusJakartaSans;

  TextStyle get body9_5SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9_5,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body9_5SemiBoldInter => body9_5SemiBoldPlusJakartaSans;

  TextStyle get label9_5SemiBoldPlusJakartaSans => body9_5SemiBoldPlusJakartaSans;

  TextStyle get label9_5SemiBoldInter => body9_5SemiBoldPlusJakartaSans;

  TextStyle get body9_5BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9_5,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body9_5BoldInter => body9_5BoldPlusJakartaSans;

  TextStyle get label9_5BoldPlusJakartaSans => body9_5BoldPlusJakartaSans;

  TextStyle get label9_5BoldInter => body9_5BoldPlusJakartaSans;

  TextStyle get body9_5ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9_5,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body9_5ExtraBoldInter => body9_5ExtraBoldPlusJakartaSans;

  TextStyle get label9_5ExtraBoldPlusJakartaSans => body9_5ExtraBoldPlusJakartaSans;

  TextStyle get label9_5ExtraBoldInter => body9_5ExtraBoldPlusJakartaSans;

  TextStyle get body9_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size9_5,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body9_5BlackInter => body9_5BlackPlusJakartaSans;

  TextStyle get label9_5BlackPlusJakartaSans => body9_5BlackPlusJakartaSans;

  TextStyle get label9_5BlackInter => body9_5BlackPlusJakartaSans;

  TextStyle get body10RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body10RegularInter => body10RegularPlusJakartaSans;

  TextStyle get label10RegularPlusJakartaSans => body10RegularPlusJakartaSans;

  TextStyle get label10RegularInter => body10RegularPlusJakartaSans;

  TextStyle get body10MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get body10MediumInter => body10MediumPlusJakartaSans;

  TextStyle get label10MediumPlusJakartaSans => body10MediumPlusJakartaSans;

  TextStyle get label10MediumInter => body10MediumPlusJakartaSans;

  TextStyle get body10SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body10SemiBoldInter => body10SemiBoldPlusJakartaSans;

  TextStyle get label10SemiBoldPlusJakartaSans => body10SemiBoldPlusJakartaSans;

  TextStyle get label10SemiBoldInter => body10SemiBoldPlusJakartaSans;

  TextStyle get body10BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body10BoldInter => body10BoldPlusJakartaSans;

  TextStyle get label10BoldPlusJakartaSans => body10BoldPlusJakartaSans;

  TextStyle get label10BoldInter => body10BoldPlusJakartaSans;

  TextStyle get body10ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body10ExtraBoldInter => body10ExtraBoldPlusJakartaSans;

  TextStyle get label10ExtraBoldPlusJakartaSans => body10ExtraBoldPlusJakartaSans;

  TextStyle get label10ExtraBoldInter => body10ExtraBoldPlusJakartaSans;

  TextStyle get body10BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body10BlackInter => body10BlackPlusJakartaSans;

  TextStyle get label10BlackPlusJakartaSans => body10BlackPlusJakartaSans;

  TextStyle get label10BlackInter => body10BlackPlusJakartaSans;

  TextStyle get body10_5RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10_5,
        fontWeight: AppFontWeights.regular,
        height: 1.35,
      );
  TextStyle get body10_5RegularInter => body10_5RegularPlusJakartaSans;

  TextStyle get label10_5RegularPlusJakartaSans => body10_5RegularPlusJakartaSans;

  TextStyle get label10_5RegularInter => body10_5RegularPlusJakartaSans;

  TextStyle get body10_5SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10_5,
        fontWeight: AppFontWeights.semiBold,
        height: 1.35,
      );
  TextStyle get body10_5SemiBoldInter => body10_5SemiBoldPlusJakartaSans;

  TextStyle get label10_5SemiBoldPlusJakartaSans => body10_5SemiBoldPlusJakartaSans;

  TextStyle get label10_5SemiBoldInter => body10_5SemiBoldPlusJakartaSans;

  TextStyle get body10_5BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10_5,
        fontWeight: AppFontWeights.bold,
        height: 1.35,
      );
  TextStyle get body10_5BoldInter => body10_5BoldPlusJakartaSans;

  TextStyle get label10_5BoldPlusJakartaSans => body10_5BoldPlusJakartaSans;

  TextStyle get label10_5BoldInter => body10_5BoldPlusJakartaSans;

  TextStyle get body10_5ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10_5,
        fontWeight: AppFontWeights.extraBold,
        height: 1.35,
      );
  TextStyle get body10_5ExtraBoldInter => body10_5ExtraBoldPlusJakartaSans;

  TextStyle get label10_5ExtraBoldPlusJakartaSans => body10_5ExtraBoldPlusJakartaSans;

  TextStyle get label10_5ExtraBoldInter => body10_5ExtraBoldPlusJakartaSans;

  TextStyle get body10_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size10_5,
        fontWeight: AppFontWeights.black,
        height: 1.35,
      );
  TextStyle get body10_5BlackInter => body10_5BlackPlusJakartaSans;

  TextStyle get label10_5BlackPlusJakartaSans => body10_5BlackPlusJakartaSans;

  TextStyle get label10_5BlackInter => body10_5BlackPlusJakartaSans;

  TextStyle get body11RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body11RegularInter => body11RegularPlusJakartaSans;

  TextStyle get label11RegularPlusJakartaSans => body11RegularPlusJakartaSans;

  TextStyle get label11RegularInter => body11RegularPlusJakartaSans;

  TextStyle get body11MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get body11MediumInter => body11MediumPlusJakartaSans;

  TextStyle get label11MediumPlusJakartaSans => body11MediumPlusJakartaSans;

  TextStyle get label11MediumInter => body11MediumPlusJakartaSans;

  TextStyle get body11SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body11SemiBoldInter => body11SemiBoldPlusJakartaSans;

  TextStyle get label11SemiBoldPlusJakartaSans => body11SemiBoldPlusJakartaSans;

  TextStyle get label11SemiBoldInter => body11SemiBoldPlusJakartaSans;

  TextStyle get body11BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body11BoldInter => body11BoldPlusJakartaSans;

  TextStyle get label11BoldPlusJakartaSans => body11BoldPlusJakartaSans;

  TextStyle get label11BoldInter => body11BoldPlusJakartaSans;

  TextStyle get body11ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body11ExtraBoldInter => body11ExtraBoldPlusJakartaSans;

  TextStyle get label11ExtraBoldPlusJakartaSans => body11ExtraBoldPlusJakartaSans;

  TextStyle get label11ExtraBoldInter => body11ExtraBoldPlusJakartaSans;

  TextStyle get body11BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body11BlackInter => body11BlackPlusJakartaSans;

  TextStyle get label11BlackPlusJakartaSans => body11BlackPlusJakartaSans;

  TextStyle get label11BlackInter => body11BlackPlusJakartaSans;

  TextStyle get body11_5RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11_5,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body11_5RegularInter => body11_5RegularPlusJakartaSans;

  TextStyle get label11_5RegularPlusJakartaSans => body11_5RegularPlusJakartaSans;

  TextStyle get label11_5RegularInter => body11_5RegularPlusJakartaSans;

  TextStyle get body11_5SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11_5,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body11_5SemiBoldInter => body11_5SemiBoldPlusJakartaSans;

  TextStyle get label11_5SemiBoldPlusJakartaSans => body11_5SemiBoldPlusJakartaSans;

  TextStyle get label11_5SemiBoldInter => body11_5SemiBoldPlusJakartaSans;

  TextStyle get body11_5BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11_5,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body11_5BoldInter => body11_5BoldPlusJakartaSans;

  TextStyle get label11_5BoldPlusJakartaSans => body11_5BoldPlusJakartaSans;

  TextStyle get label11_5BoldInter => body11_5BoldPlusJakartaSans;

  TextStyle get body11_5ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11_5,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body11_5ExtraBoldInter => body11_5ExtraBoldPlusJakartaSans;

  TextStyle get label11_5ExtraBoldPlusJakartaSans => body11_5ExtraBoldPlusJakartaSans;

  TextStyle get label11_5ExtraBoldInter => body11_5ExtraBoldPlusJakartaSans;

  TextStyle get body11_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size11_5,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body11_5BlackInter => body11_5BlackPlusJakartaSans;

  TextStyle get label11_5BlackPlusJakartaSans => body11_5BlackPlusJakartaSans;

  TextStyle get label11_5BlackInter => body11_5BlackPlusJakartaSans;

  TextStyle get body12RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body12RegularInter => body12RegularPlusJakartaSans;

  TextStyle get label12RegularPlusJakartaSans => body12RegularPlusJakartaSans;

  TextStyle get label12RegularInter => body12RegularPlusJakartaSans;

  TextStyle get body12MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get body12MediumInter => body12MediumPlusJakartaSans;

  TextStyle get label12MediumPlusJakartaSans => body12MediumPlusJakartaSans;

  TextStyle get label12MediumInter => body12MediumPlusJakartaSans;

  TextStyle get body12SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body12SemiBoldInter => body12SemiBoldPlusJakartaSans;

  TextStyle get label12SemiBoldPlusJakartaSans => body12SemiBoldPlusJakartaSans;

  TextStyle get label12SemiBoldInter => body12SemiBoldPlusJakartaSans;

  TextStyle get body12BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body12BoldInter => body12BoldPlusJakartaSans;

  TextStyle get label12BoldPlusJakartaSans => body12BoldPlusJakartaSans;

  TextStyle get label12BoldInter => body12BoldPlusJakartaSans;

  TextStyle get body12ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body12ExtraBoldInter => body12ExtraBoldPlusJakartaSans;

  TextStyle get label12ExtraBoldPlusJakartaSans => body12ExtraBoldPlusJakartaSans;

  TextStyle get label12ExtraBoldInter => body12ExtraBoldPlusJakartaSans;

  TextStyle get body12BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body12BlackInter => body12BlackPlusJakartaSans;

  TextStyle get label12BlackPlusJakartaSans => body12BlackPlusJakartaSans;

  TextStyle get label12BlackInter => body12BlackPlusJakartaSans;

  TextStyle get body12_5RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12_5,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body12_5RegularInter => body12_5RegularPlusJakartaSans;

  TextStyle get label12_5RegularPlusJakartaSans => body12_5RegularPlusJakartaSans;

  TextStyle get label12_5RegularInter => body12_5RegularPlusJakartaSans;

  TextStyle get body12_5ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12_5,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body12_5ExtraBoldInter => body12_5ExtraBoldPlusJakartaSans;

  TextStyle get label12_5ExtraBoldPlusJakartaSans => body12_5ExtraBoldPlusJakartaSans;

  TextStyle get label12_5ExtraBoldInter => body12_5ExtraBoldPlusJakartaSans;

  TextStyle get body12_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size12_5,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body12_5BlackInter => body12_5BlackPlusJakartaSans;

  TextStyle get label12_5BlackPlusJakartaSans => body12_5BlackPlusJakartaSans;

  TextStyle get label12_5BlackInter => body12_5BlackPlusJakartaSans;

  TextStyle get body13RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size13,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body13RegularInter => body13RegularPlusJakartaSans;

  TextStyle get label13RegularPlusJakartaSans => body13RegularPlusJakartaSans;

  TextStyle get label13RegularInter => body13RegularPlusJakartaSans;

  TextStyle get body13MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size13,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get body13MediumInter => body13MediumPlusJakartaSans;

  TextStyle get label13MediumPlusJakartaSans => body13MediumPlusJakartaSans;

  TextStyle get label13MediumInter => body13MediumPlusJakartaSans;

  TextStyle get body13SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size13,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body13SemiBoldInter => body13SemiBoldPlusJakartaSans;

  TextStyle get label13SemiBoldPlusJakartaSans => body13SemiBoldPlusJakartaSans;

  TextStyle get label13SemiBoldInter => body13SemiBoldPlusJakartaSans;

  TextStyle get body13BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size13,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body13BoldInter => body13BoldPlusJakartaSans;

  TextStyle get label13BoldPlusJakartaSans => body13BoldPlusJakartaSans;

  TextStyle get label13BoldInter => body13BoldPlusJakartaSans;

  TextStyle get body13ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size13,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body13ExtraBoldInter => body13ExtraBoldPlusJakartaSans;

  TextStyle get label13ExtraBoldPlusJakartaSans => body13ExtraBoldPlusJakartaSans;

  TextStyle get label13ExtraBoldInter => body13ExtraBoldPlusJakartaSans;

  TextStyle get body13BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size13,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body13BlackInter => body13BlackPlusJakartaSans;

  TextStyle get label13BlackPlusJakartaSans => body13BlackPlusJakartaSans;

  TextStyle get label13BlackInter => body13BlackPlusJakartaSans;

  TextStyle get body13_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size13_5,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body13_5BlackInter => body13_5BlackPlusJakartaSans;

  TextStyle get body14RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body14RegularInter => body14RegularPlusJakartaSans;

  TextStyle get title14RegularPlusJakartaSans => body14RegularPlusJakartaSans;

  TextStyle get title14RegularInter => body14RegularPlusJakartaSans;

  TextStyle get body14MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get body14MediumInter => body14MediumPlusJakartaSans;

  TextStyle get title14MediumPlusJakartaSans => body14MediumPlusJakartaSans;

  TextStyle get title14MediumInter => body14MediumPlusJakartaSans;

  TextStyle get body14SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body14SemiBoldInter => body14SemiBoldPlusJakartaSans;

  TextStyle get title14SemiBoldPlusJakartaSans => body14SemiBoldPlusJakartaSans;

  TextStyle get title14SemiBoldInter => body14SemiBoldPlusJakartaSans;

  TextStyle get body14BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body14BoldInter => body14BoldPlusJakartaSans;

  TextStyle get title14BoldPlusJakartaSans => body14BoldPlusJakartaSans;

  TextStyle get title14BoldInter => body14BoldPlusJakartaSans;

  TextStyle get body14ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body14ExtraBoldInter => body14ExtraBoldPlusJakartaSans;

  TextStyle get title14ExtraBoldPlusJakartaSans => body14ExtraBoldPlusJakartaSans;

  TextStyle get title14ExtraBoldInter => body14ExtraBoldPlusJakartaSans;

  TextStyle get body14BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body14BlackInter => body14BlackPlusJakartaSans;

  TextStyle get title14BlackPlusJakartaSans => body14BlackPlusJakartaSans;

  TextStyle get title14BlackInter => body14BlackPlusJakartaSans;

  TextStyle get body15RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size15,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body15RegularInter => body15RegularPlusJakartaSans;

  TextStyle get title15RegularPlusJakartaSans => body15RegularPlusJakartaSans;

  TextStyle get title15RegularInter => body15RegularPlusJakartaSans;

  TextStyle get body15MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size15,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get body15MediumInter => body15MediumPlusJakartaSans;

  TextStyle get title15MediumPlusJakartaSans => body15MediumPlusJakartaSans;

  TextStyle get title15MediumInter => body15MediumPlusJakartaSans;

  TextStyle get body15SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size15,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body15SemiBoldInter => body15SemiBoldPlusJakartaSans;

  TextStyle get title15SemiBoldPlusJakartaSans => body15SemiBoldPlusJakartaSans;

  TextStyle get title15SemiBoldInter => body15SemiBoldPlusJakartaSans;

  TextStyle get body15BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size15,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body15BoldInter => body15BoldPlusJakartaSans;

  TextStyle get title15BoldPlusJakartaSans => body15BoldPlusJakartaSans;

  TextStyle get title15BoldInter => body15BoldPlusJakartaSans;

  TextStyle get body15ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size15,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body15ExtraBoldInter => body15ExtraBoldPlusJakartaSans;

  TextStyle get title15ExtraBoldPlusJakartaSans => body15ExtraBoldPlusJakartaSans;

  TextStyle get title15ExtraBoldInter => body15ExtraBoldPlusJakartaSans;

  TextStyle get body15BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size15,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body15BlackInter => body15BlackPlusJakartaSans;

  TextStyle get title15BlackPlusJakartaSans => body15BlackPlusJakartaSans;

  TextStyle get title15BlackInter => body15BlackPlusJakartaSans;

  TextStyle get body16RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size16,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get body16RegularInter => body16RegularPlusJakartaSans;

  TextStyle get title16RegularPlusJakartaSans => body16RegularPlusJakartaSans;

  TextStyle get title16RegularInter => body16RegularPlusJakartaSans;

  TextStyle get body16MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size16,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get body16MediumInter => body16MediumPlusJakartaSans;

  TextStyle get title16MediumPlusJakartaSans => body16MediumPlusJakartaSans;

  TextStyle get title16MediumInter => body16MediumPlusJakartaSans;

  TextStyle get body16SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size16,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get body16SemiBoldInter => body16SemiBoldPlusJakartaSans;

  TextStyle get title16SemiBoldPlusJakartaSans => body16SemiBoldPlusJakartaSans;

  TextStyle get title16SemiBoldInter => body16SemiBoldPlusJakartaSans;

  TextStyle get body16BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size16,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get body16BoldInter => body16BoldPlusJakartaSans;

  TextStyle get title16BoldPlusJakartaSans => body16BoldPlusJakartaSans;

  TextStyle get title16BoldInter => body16BoldPlusJakartaSans;

  TextStyle get body16ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size16,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get body16ExtraBoldInter => body16ExtraBoldPlusJakartaSans;

  TextStyle get title16ExtraBoldPlusJakartaSans => body16ExtraBoldPlusJakartaSans;

  TextStyle get title16ExtraBoldInter => body16ExtraBoldPlusJakartaSans;

  TextStyle get body16BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size16,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body16BlackInter => body16BlackPlusJakartaSans;

  TextStyle get title16BlackPlusJakartaSans => body16BlackPlusJakartaSans;

  TextStyle get title16BlackInter => body16BlackPlusJakartaSans;

  TextStyle get body16_5BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size16_5,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get body16_5BlackInter => body16_5BlackPlusJakartaSans;

  TextStyle get title17RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size17,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get title17RegularInter => title17RegularPlusJakartaSans;

  TextStyle get body17RegularPlusJakartaSans => title17RegularPlusJakartaSans;

  TextStyle get body17RegularInter => title17RegularPlusJakartaSans;

  TextStyle get title17MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size17,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get title17MediumInter => title17MediumPlusJakartaSans;

  TextStyle get body17MediumPlusJakartaSans => title17MediumPlusJakartaSans;

  TextStyle get body17MediumInter => title17MediumPlusJakartaSans;

  TextStyle get title17SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size17,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get title17SemiBoldInter => title17SemiBoldPlusJakartaSans;

  TextStyle get body17SemiBoldPlusJakartaSans => title17SemiBoldPlusJakartaSans;

  TextStyle get body17SemiBoldInter => title17SemiBoldPlusJakartaSans;

  TextStyle get title17BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size17,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get title17BoldInter => title17BoldPlusJakartaSans;

  TextStyle get body17BoldPlusJakartaSans => title17BoldPlusJakartaSans;

  TextStyle get body17BoldInter => title17BoldPlusJakartaSans;

  TextStyle get title17ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size17,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get title17ExtraBoldInter => title17ExtraBoldPlusJakartaSans;

  TextStyle get body17ExtraBoldPlusJakartaSans => title17ExtraBoldPlusJakartaSans;

  TextStyle get body17ExtraBoldInter => title17ExtraBoldPlusJakartaSans;

  TextStyle get title17BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size17,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get title17BlackInter => title17BlackPlusJakartaSans;

  TextStyle get body17BlackPlusJakartaSans => title17BlackPlusJakartaSans;

  TextStyle get body17BlackInter => title17BlackPlusJakartaSans;

  TextStyle get title18RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size18,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get title18RegularInter => title18RegularPlusJakartaSans;

  TextStyle get body18RegularPlusJakartaSans => title18RegularPlusJakartaSans;

  TextStyle get body18RegularInter => title18RegularPlusJakartaSans;

  TextStyle get title18MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size18,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get title18MediumInter => title18MediumPlusJakartaSans;

  TextStyle get body18MediumPlusJakartaSans => title18MediumPlusJakartaSans;

  TextStyle get body18MediumInter => title18MediumPlusJakartaSans;

  TextStyle get title18SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size18,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get title18SemiBoldInter => title18SemiBoldPlusJakartaSans;

  TextStyle get body18SemiBoldPlusJakartaSans => title18SemiBoldPlusJakartaSans;

  TextStyle get body18SemiBoldInter => title18SemiBoldPlusJakartaSans;

  TextStyle get title18BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size18,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get title18BoldInter => title18BoldPlusJakartaSans;

  TextStyle get body18BoldPlusJakartaSans => title18BoldPlusJakartaSans;

  TextStyle get body18BoldInter => title18BoldPlusJakartaSans;

  TextStyle get title18ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size18,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get title18ExtraBoldInter => title18ExtraBoldPlusJakartaSans;

  TextStyle get body18ExtraBoldPlusJakartaSans => title18ExtraBoldPlusJakartaSans;

  TextStyle get body18ExtraBoldInter => title18ExtraBoldPlusJakartaSans;

  TextStyle get title18BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size18,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get title18BlackInter => title18BlackPlusJakartaSans;

  TextStyle get body18BlackPlusJakartaSans => title18BlackPlusJakartaSans;

  TextStyle get body18BlackInter => title18BlackPlusJakartaSans;

  TextStyle get title19BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size19,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get title19BlackInter => title19BlackPlusJakartaSans;

  TextStyle get body19BlackPlusJakartaSans => title19BlackPlusJakartaSans;

  TextStyle get body19BlackInter => title19BlackPlusJakartaSans;

  TextStyle get title20RegularPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size20,
        fontWeight: AppFontWeights.regular,
      );
  TextStyle get title20RegularInter => title20RegularPlusJakartaSans;

  TextStyle get body20RegularPlusJakartaSans => title20RegularPlusJakartaSans;

  TextStyle get body20RegularInter => title20RegularPlusJakartaSans;

  TextStyle get title20MediumPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size20,
        fontWeight: AppFontWeights.medium,
      );
  TextStyle get title20MediumInter => title20MediumPlusJakartaSans;

  TextStyle get body20MediumPlusJakartaSans => title20MediumPlusJakartaSans;

  TextStyle get body20MediumInter => title20MediumPlusJakartaSans;

  TextStyle get title20SemiBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size20,
        fontWeight: AppFontWeights.semiBold,
      );
  TextStyle get title20SemiBoldInter => title20SemiBoldPlusJakartaSans;

  TextStyle get body20SemiBoldPlusJakartaSans => title20SemiBoldPlusJakartaSans;

  TextStyle get body20SemiBoldInter => title20SemiBoldPlusJakartaSans;

  TextStyle get title20BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size20,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get title20BoldInter => title20BoldPlusJakartaSans;

  TextStyle get body20BoldPlusJakartaSans => title20BoldPlusJakartaSans;

  TextStyle get body20BoldInter => title20BoldPlusJakartaSans;

  TextStyle get title20ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size20,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get title20ExtraBoldInter => title20ExtraBoldPlusJakartaSans;

  TextStyle get body20ExtraBoldPlusJakartaSans => title20ExtraBoldPlusJakartaSans;

  TextStyle get body20ExtraBoldInter => title20ExtraBoldPlusJakartaSans;

  TextStyle get title20BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size20,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get title20BlackInter => title20BlackPlusJakartaSans;

  TextStyle get body20BlackPlusJakartaSans => title20BlackPlusJakartaSans;

  TextStyle get body20BlackInter => title20BlackPlusJakartaSans;

  TextStyle get title21ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size21,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get title21ExtraBoldInter => title21ExtraBoldPlusJakartaSans;

  TextStyle get body21ExtraBoldPlusJakartaSans => title21ExtraBoldPlusJakartaSans;

  TextStyle get body21ExtraBoldInter => title21ExtraBoldPlusJakartaSans;

  TextStyle get title21BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size21,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get title21BlackInter => title21BlackPlusJakartaSans;

  TextStyle get body21BlackPlusJakartaSans => title21BlackPlusJakartaSans;

  TextStyle get body21BlackInter => title21BlackPlusJakartaSans;

  TextStyle get title22ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size22,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get title22ExtraBoldInter => title22ExtraBoldPlusJakartaSans;

  TextStyle get body22ExtraBoldPlusJakartaSans => title22ExtraBoldPlusJakartaSans;

  TextStyle get body22ExtraBoldInter => title22ExtraBoldPlusJakartaSans;

  TextStyle get title22BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size22,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get title22BlackInter => title22BlackPlusJakartaSans;

  TextStyle get body22BlackPlusJakartaSans => title22BlackPlusJakartaSans;

  TextStyle get body22BlackInter => title22BlackPlusJakartaSans;

  TextStyle get title23ExtraBoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size23,
        fontWeight: AppFontWeights.extraBold,
      );
  TextStyle get title23ExtraBoldInter => title23ExtraBoldPlusJakartaSans;

  TextStyle get body23ExtraBoldPlusJakartaSans => title23ExtraBoldPlusJakartaSans;

  TextStyle get body23ExtraBoldInter => title23ExtraBoldPlusJakartaSans;

  TextStyle get title23BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size23,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get title23BlackInter => title23BlackPlusJakartaSans;

  TextStyle get body23BlackPlusJakartaSans => title23BlackPlusJakartaSans;

  TextStyle get body23BlackInter => title23BlackPlusJakartaSans;

  TextStyle get heading24BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size24,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get heading24BoldInter => heading24BoldPlusJakartaSans;

  TextStyle get body24BoldPlusJakartaSans => heading24BoldPlusJakartaSans;

  TextStyle get body24BoldInter => heading24BoldPlusJakartaSans;

  TextStyle get heading24BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size24,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get heading24BlackInter => heading24BlackPlusJakartaSans;

  TextStyle get body24BlackPlusJakartaSans => heading24BlackPlusJakartaSans;

  TextStyle get body24BlackInter => heading24BlackPlusJakartaSans;

  TextStyle get heading25BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size25,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get heading25BlackInter => heading25BlackPlusJakartaSans;

  TextStyle get body25BlackPlusJakartaSans => heading25BlackPlusJakartaSans;

  TextStyle get body25BlackInter => heading25BlackPlusJakartaSans;

  TextStyle get heading27BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size27,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get heading27BlackInter => heading27BlackPlusJakartaSans;

  TextStyle get body27BlackPlusJakartaSans => heading27BlackPlusJakartaSans;

  TextStyle get body27BlackInter => heading27BlackPlusJakartaSans;

  TextStyle get heading28BoldPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size28,
        fontWeight: AppFontWeights.bold,
      );
  TextStyle get heading28BoldInter => heading28BoldPlusJakartaSans;

  TextStyle get body28BoldPlusJakartaSans => heading28BoldPlusJakartaSans;

  TextStyle get body28BoldInter => heading28BoldPlusJakartaSans;

  TextStyle get heading28BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size28,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get heading28BlackInter => heading28BlackPlusJakartaSans;

  TextStyle get body28BlackPlusJakartaSans => heading28BlackPlusJakartaSans;

  TextStyle get body28BlackInter => heading28BlackPlusJakartaSans;

  TextStyle get heading30BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size30,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get heading30BlackInter => heading30BlackPlusJakartaSans;

  TextStyle get body30BlackPlusJakartaSans => heading30BlackPlusJakartaSans;

  TextStyle get body30BlackInter => heading30BlackPlusJakartaSans;

  TextStyle get display32BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size32,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get display32BlackInter => display32BlackPlusJakartaSans;

  TextStyle get body32BlackPlusJakartaSans => display32BlackPlusJakartaSans;

  TextStyle get body32BlackInter => display32BlackPlusJakartaSans;

  TextStyle get display34BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size34,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get display34BlackInter => display34BlackPlusJakartaSans;

  TextStyle get body34BlackPlusJakartaSans => display34BlackPlusJakartaSans;

  TextStyle get body34BlackInter => display34BlackPlusJakartaSans;

  TextStyle get display36BlackPlusJakartaSans => TextStyle(
        fontFamily: FontHelper.current,
        fontSize: AppFontSizes.size36,
        fontWeight: AppFontWeights.black,
      );
  TextStyle get display36BlackInter => display36BlackPlusJakartaSans;

  TextStyle get body36BlackPlusJakartaSans => display36BlackPlusJakartaSans;

  TextStyle get body36BlackInter => display36BlackPlusJakartaSans;

  // ===========================================================================
  // PUBLIC SANS TYPOGRAPHY GETTERS (PRESERVED)
  // ===========================================================================

  TextStyle get body12RegularPublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.regular,
      );

  TextStyle get body12BoldPublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size12,
        fontWeight: AppFontWeights.bold,
      );

  TextStyle get body14RegularPublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.regular,
      );

  TextStyle get body14MediumPublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.medium,
      );

  TextStyle get body14SemiBoldPublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.semiBold,
      );

  TextStyle get body14BoldPublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size14,
        fontWeight: AppFontWeights.bold,
      );

  TextStyle get title18BoldPublicSans => TextStyle(
        fontFamily: FontHelper.publicSans,
        fontSize: AppFontSizes.size18,
        fontWeight: AppFontWeights.bold,
      );
}
