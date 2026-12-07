import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'look.dart';

/// Brand colour — follows the chosen look (Settings › Look). Classic is Orison indigo #4F46E5.
Color get orisonRed => AppLook.primary;
Color get orisonIndigo => AppLook.primary;
const ink = Color(0xFF171717);
const canvas = Color(0xFFF6F7F9);

/// [invertedDark] is true when dark mode is drawn by the colour filter in app.dart;
/// the status bar icons then need to be light.
ThemeData buildTheme({bool invertedDark = false}) => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: orisonRed,
        primary: orisonRed,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: canvas,
      fontFamily: 'sans-serif',
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: invertedDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFE9E9EC)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE1E1E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE1E1E5)),
        ),
      ),
    );
