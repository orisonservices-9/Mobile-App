import 'dart:convert';

import '../models/app_session.dart';
import 'app_settings.dart';

/// Remembers the signed-in session so fingerprint / Face ID can reopen the app
/// without a new OTP. Production builds should keep the auth token in
/// platform secure storage (Keychain / Keystore) instead of SharedPreferences.
abstract final class SessionStore {
  static const _key = 'saved_session';

  static Future<void> save(AppSession session) =>
      AppSettings.instance.prefs.setString(
        _key,
        jsonEncode({
          'userId': session.userId,
          'name': session.name,
          'mobile': session.mobile,
          'role': session.role.name,
        }),
      );

  static AppSession? read() {
    final raw = AppSettings.instance.prefs.getString(_key);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return AppSession(
        userId: map['userId'] as String,
        name: map['name'] as String,
        mobile: map['mobile'] as String,
        role: AppUserRole.values.byName(map['role'] as String),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() => AppSettings.instance.prefs.remove(_key);
}
