import 'package:flutter/material.dart';

/// Centralized Elevation and BoxShadow definitions for the School App.
abstract final class AppShadows {
  AppShadows._();

  /// Standard card elevation shadow
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Elevated card / modal dialog shadow
  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  /// Hero card drop shadow
  static const List<BoxShadow> hero = [
    BoxShadow(
      color: Color(0x2010203F),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  /// Subtle floating element shadow
  static const List<BoxShadow> subtle = [
    BoxShadow(
      color: Color(0x06000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];
}
