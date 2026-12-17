import 'package:flutter/material.dart';

/// The app has one look: Classic, the colourful Orison indigo design.
/// (The Minimal / Classic / Custom choice was removed on 11 Dec 2026; screens still call
/// these helpers, so they stay as simple pass-throughs.)
abstract final class AppLook {
  static const classicPrimary = Color(0xFF4F46E5);

  static bool get isClassic => true;

  /// Main accent: buttons, selected tabs, links and small highlights.
  static Color get primary => classicPrimary;

  /// Gradients are shown exactly as each screen designs them.
  static LinearGradient gradient(LinearGradient g) => g;
}
