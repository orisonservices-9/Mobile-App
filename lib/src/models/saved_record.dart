import 'package:equatable/equatable.dart';

/// Something a teacher or the Director wrote in the app (a behaviour note, a support plan, a follow-up, ...).
/// [area] says which screen it belongs to.
class SavedRecord extends Equatable {
  const SavedRecord({
    required this.id,
    required this.area,
    required this.title,
    required this.details,
    required this.savedAt,
    this.status = 'Saved',
  });

  factory SavedRecord.fromJson(Map<String, dynamic> json) => SavedRecord(
        id: json['id'] as String,
        area: json['area'] as String,
        title: json['title'] as String,
        details: json['details'] as String? ?? '',
        savedAt: DateTime.parse(json['savedAt'] as String),
        status: json['status'] as String? ?? 'Saved',
      );

  final String id;
  final String area;
  final String title;
  final String details;
  final DateTime savedAt;
  final String status;

  Map<String, Object?> toJson() => {
        'id': id,
        'area': area,
        'title': title,
        'details': details,
        'savedAt': savedAt.toIso8601String(),
        'status': status,
      };

  @override
  List<Object?> get props => [id, area, title, details, savedAt, status];
}

/// One student's line in a marks sheet. Empty marks are null, never 0, so a missing mark is not mistaken for zero.
class MarkEntry extends Equatable {
  const MarkEntry({this.written, this.practical, this.status = 'Present'});

  factory MarkEntry.fromJson(Map<String, dynamic> json) => MarkEntry(
        written: json['written'] as int?,
        practical: json['practical'] as int?,
        status: json['status'] as String? ?? 'Present',
      );

  final int? written;
  final int? practical;
  final String status;

  Map<String, Object?> toJson() =>
      {'written': written, 'practical': practical, 'status': status};

  @override
  List<Object?> get props => [written, practical, status];
}

/// A marks sheet for one class, assessment and subject. The maximum marks are part of the sheet, like on the website
/// (max_written / max_practical), because exams do not all use the same totals.
class MarksSheet extends Equatable {
  const MarksSheet({
    required this.classId,
    required this.assessment,
    required this.subject,
    required this.entries,
    this.maxWritten = 70,
    this.maxPractical = 30,
    this.status = 'Draft',
    this.savedAt,
  });

  factory MarksSheet.fromJson(Map<String, dynamic> json) => MarksSheet(
        classId: json['classId'] as String,
        assessment: json['assessment'] as String,
        subject: json['subject'] as String,
        maxWritten: json['maxWritten'] as int? ?? 70,
        maxPractical: json['maxPractical'] as int? ?? 30,
        status: json['status'] as String? ?? 'Draft',
        savedAt: DateTime.tryParse(json['savedAt'] as String? ?? ''),
        entries: {
          for (final e in (json['entries'] as Map).entries)
            e.key as String:
                MarkEntry.fromJson((e.value as Map).cast<String, dynamic>()),
        },
      );

  final String classId;
  final String assessment;
  final String subject;
  final int maxWritten;
  final int maxPractical;
  final String status; // Draft | Submitted
  final DateTime? savedAt;
  final Map<String, MarkEntry> entries;

  String get key => '$classId|$assessment|$subject';
  bool get submitted => status == 'Submitted';

  /// What stops this sheet from being submitted, or null when it is ready.
  String? problemWith(Iterable<String> studentIds, {required bool complete}) {
    if (maxWritten < 0 || maxPractical < 0 || maxWritten + maxPractical <= 0) {
      return 'Enter the maximum marks.';
    }
    for (final id in studentIds) {
      final e = entries[id] ?? const MarkEntry();
      if (e.status != 'Present') continue;
      if ((e.written ?? 0) > maxWritten || (e.practical ?? 0) > maxPractical) {
        return 'Some marks are more than the maximum.';
      }
      if (complete &&
          ((maxWritten > 0 && e.written == null) ||
              (maxPractical > 0 && e.practical == null))) {
        return 'Enter marks for every student who was present.';
      }
    }
    return null;
  }

  /// Percentage for a student, or null when marks are missing or the student did not write the exam.
  double? percentFor(String studentId) {
    final e = entries[studentId];
    if (e == null || e.status != 'Present') return null;
    if ((maxWritten > 0 && e.written == null) ||
        (maxPractical > 0 && e.practical == null)) {
      return null;
    }
    final max = maxWritten + maxPractical;
    if (max <= 0) return null;
    return ((e.written ?? 0) + (e.practical ?? 0)) * 100 / max;
  }

  MarksSheet copyWith({String? status, DateTime? savedAt}) => MarksSheet(
        classId: classId,
        assessment: assessment,
        subject: subject,
        entries: entries,
        maxWritten: maxWritten,
        maxPractical: maxPractical,
        status: status ?? this.status,
        savedAt: savedAt ?? this.savedAt,
      );

  Map<String, Object?> toJson() => {
        'classId': classId,
        'assessment': assessment,
        'subject': subject,
        'maxWritten': maxWritten,
        'maxPractical': maxPractical,
        'status': status,
        'savedAt': savedAt?.toIso8601String(),
        'entries': {for (final e in entries.entries) e.key: e.value.toJson()},
      };

  @override
  List<Object?> get props => [
        classId, assessment, subject, maxWritten, maxPractical, status, savedAt, entries, //
      ];
}

/// The same grade steps as the school server (grade_for in server.py).
String gradeFor(num percent) => percent >= 90
    ? 'A+'
    : percent >= 80
        ? 'A'
        : percent >= 70
            ? 'B+'
            : percent >= 60
                ? 'B'
                : percent >= 40
                    ? 'C'
                    : 'F';
