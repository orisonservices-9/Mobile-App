import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide preferences: theme, language, notifications and fingerprint unlock.
/// Saved on the device with SharedPreferences and applied instantly.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs);

  static late AppSettings instance;

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    instance = AppSettings._(prefs);
    return instance;
  }

  final SharedPreferences _prefs;

  /// 'system', 'light' or 'dark'.
  String get themeChoice => _prefs.getString('theme') ?? 'system';
  ThemeMode get themeMode => switch (themeChoice) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };
  Future<void> setThemeChoice(String value) async {
    await _prefs.setString('theme', value);
    notifyListeners();
  }

  /// 'en', 'te' or 'hi'.
  String get languageCode => _prefs.getString('language') ?? 'en';
  Locale get locale => Locale(languageCode);
  Future<void> setLanguageCode(String code) async {
    await _prefs.setString('language', code);
    notifyListeners();
  }

  bool get notificationsEnabled => _prefs.getBool('notifications') ?? true;
  Future<void> setNotificationsEnabled(bool value) async {
    await _prefs.setBool('notifications', value);
    notifyListeners();
  }

  bool get biometricEnabled => _prefs.getBool('biometric') ?? false;
  bool get biometricPrompted => _prefs.getBool('biometric_prompted') ?? false;
  Future<void> setBiometricEnabled(bool value) async {
    await _prefs.setBool('biometric', value);
    await _prefs.setBool('biometric_prompted', true);
    notifyListeners();
  }

  /// Called on log out so the next person to sign in is asked again.
  Future<void> resetBiometric() async {
    await _prefs.remove('biometric');
    await _prefs.remove('biometric_prompted');
    notifyListeners();
  }

  SharedPreferences get prefs => _prefs;
}

/// Language names shown in pickers, keyed by language code.
const kLanguages = <String, String>{
  'en': 'English',
  'te': 'తెలుగు (Telugu)',
  'hi': 'हिन्दी (Hindi)',
};
