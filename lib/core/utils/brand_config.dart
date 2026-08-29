import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

abstract final class SchoolBrand {
  static const schoolName = 'Orison International School';
  static const appName = 'Orison School';
  static const shortName = 'ORISON';
  static const campus = 'Main Campus';
  static const primary = AppColors.primary;
  static const teacherAccent = AppColors.teacherAccent;

  // Set this to a bundled school-logo asset for each white-label release.
  static const String? logoAsset = null;
}
