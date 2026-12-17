import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps small lists on this phone until the school server can store them. If the phone's storage cannot be opened,
/// saving throws, so a screen never says "saved" when nothing was kept.
class DeviceStore {
  static Future<List<Map<String, dynamic>>> read(String key) async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  static Future<void> write(String key, List<Map<String, Object?>> rows) async {
    final ok = await (await SharedPreferences.getInstance())
        .setString(key, jsonEncode(rows));
    if (!ok) throw StateError('Could not save on this phone.');
  }
}
