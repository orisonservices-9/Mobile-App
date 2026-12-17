import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../data/orison_repository.dart';
import 'app_settings.dart';
import 'connectivity_check.dart';

/// Offline mode: watches the connection and keeps an outbox of changes made
/// while offline (attendance, class diary). They are sent automatically when
/// the phone is back online.
class OfflineService with WidgetsBindingObserver {
  OfflineService._(this.repository);

  static OfflineService? _instance;
  static OfflineService get instance => _instance!;
  static bool get isStarted => _instance != null;

  /// True only when the service is running and the phone has no internet.
  static bool get isOffline => _instance != null && !_instance!.online.value;
  static const _key = 'offline_outbox';

  static Future<void> start(OrisonRepository repository) async {
    final service = OfflineService._(repository);
    _instance = service;
    WidgetsBinding.instance.addObserver(service);
    service._count(service._read());
    service._timer =
        Timer.periodic(const Duration(seconds: 20), (_) => service.check());
    unawaited(service.check());
  }

  final OrisonRepository repository;
  final online = ValueNotifier<bool>(true);
  final pending = ValueNotifier<int>(0);
  final lastSynced = ValueNotifier<DateTime?>(null);

  /// Attendance the school did not accept. It stays on the phone until the teacher submits that day again.
  final refused = ValueNotifier<int>(0);
  Timer? _timer;
  bool _syncing = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  Future<bool> check() async {
    final now = await hasInternet();
    final cameBack = now && !online.value;
    online.value = now;
    if (now && (cameBack || pending.value > 0)) await sync();
    return now;
  }

  List<Map<String, dynamic>> _read() {
    final raw = AppSettings.instance.prefs.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> _write(List<Map<String, dynamic>> items) async {
    await AppSettings.instance.prefs.setString(_key, jsonEncode(items));
    _count(items);
  }

  void _count(List<Map<String, dynamic>> items) {
    final no = items.where((e) => e['refused'] == true).length;
    refused.value = no;
    pending.value = items.length - no;
  }

  /// Call after attendance for this class and date was saved, so an older waiting copy is not sent again.
  Future<void> clearAttendance(String classId, DateTime date) async {
    final items = _read();
    final left = items
        .where((e) => !(e['type'] == 'attendance' &&
            e['classId'] == classId &&
            e['date'] == date.toIso8601String()))
        .toList();
    if (left.length != items.length) await _write(left);
  }

  Future<void> queueAttendance(
      String classId, DateTime date, Map<String, String> statuses) async {
    final items = _read()
      ..removeWhere((e) =>
          e['type'] == 'attendance' &&
          e['classId'] == classId &&
          e['date'] == date.toIso8601String())
      ..add({
        'type': 'attendance',
        'classId': classId,
        'date': date.toIso8601String(),
        'statuses': statuses
      });
    await _write(items);
  }

  Future<void> queueDiary(String subject, String text, String postedBy,
      {String? classLabel,
      DateTime? forDate,
      String homework = '',
      String parentNote = ''}) async {
    await _write(_read()
      ..add({
        'type': 'diary',
        'subject': subject,
        'text': text,
        'postedBy': postedBy,
        'classLabel': classLabel,
        'forDate': forDate?.toIso8601String(),
        'homework': homework,
        'parentNote': parentNote,
      }));
  }

  Future<void> sync() async {
    if (_syncing) return;
    _syncing = true;
    try {
      final items = _read();
      final failed = <Map<String, dynamic>>[];
      var sent = 0;
      for (final item in items) {
        if (item['refused'] == true) {
          failed.add(item); // needs the teacher, not another try
          continue;
        }
        try {
          switch (item['type']) {
            case 'attendance':
              final saved = await repository.submitTeacherAttendance(
                classId: item['classId'] as String,
                date: DateTime.parse(item['date'] as String),
                statuses: (item['statuses'] as Map).cast<String, String>(),
              );
              if (!saved) {
                failed.add({...item, 'refused': true});
                continue;
              }
            case 'diary':
              await repository.postClassDiary(
                subject: item['subject'] as String,
                text: item['text'] as String,
                postedBy: item['postedBy'] as String,
                classLabel: item['classLabel'] as String?,
                forDate: item['forDate'] == null
                    ? null
                    : DateTime.parse(item['forDate'] as String),
                homework: (item['homework'] as String?) ?? '',
                parentNote: (item['parentNote'] as String?) ?? '',
              );
          }
          sent++;
        } catch (_) {
          failed.add(item);
        }
      }
      await _write(failed);
      if (sent > 0) {
        lastSynced.value = DateTime.now();
      }
    } finally {
      _syncing = false;
    }
  }

  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}
