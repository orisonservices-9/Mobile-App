import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/leadership_models.dart';
import '../widgets/saved_records.dart';

/// A heading, its columns and its rows.
typedef ReportTable = (String, List<String>, List<List<String>>);

String _rs(double v) =>
    'Rs. ${NumberFormat.decimalPattern('en_IN').format(v.round())}';
String _pc(double v) => '${v.toStringAsFixed(1)}%';

/// What goes into each report: only figures the app already holds, so a report never shows made-up numbers.
List<ReportTable> leadershipReportTables(String title, LeadershipSnapshot d) {
  const fig = ['What', 'Figure'];
  final lower = title.toLowerCase();
  if (lower.contains('academic')) {
    return [
      (
        'Classes',
        ['Class', 'Pass', 'Average', 'Need help', 'Best subject', 'Weak subject'],
        [
          for (final c in d.academics)
            [
              c.className, _pc(c.passPercentage), _pc(c.average), '${c.supportStudents}', c.topSubject, c.weakSubject //
            ]
        ]
      ),
      (
        'Teachers',
        ['Teacher', 'Subject', 'Student average', 'Lesson plans done'],
        [
          for (final t in d.teacherPerformance)
            [t.name, t.subject, _pc(t.studentAverage), _pc(t.lessonPlanCompletion)]
        ]
      ),
    ];
  }
  if (lower.contains('fee')) {
    return [
      (
        'Fees',
        fig,
        [
          ['Collected today', _rs(d.collectedToday)],
          ['Still to collect', _rs(d.outstandingFees)],
          ['Collected so far', _pc(d.collectionProgress)],
          ['Overdue accounts', '${d.overdueFeeAccounts}'],
        ]
      ),
      (
        'Students who owe',
        ['Admission no.', 'Student', 'Class', 'Fee', 'Amount'],
        [
          for (final s in d.outstandingFeeStudents)
            [s.admissionNumber, s.studentName, s.className, s.feeCategory, _rs(s.outstandingAmount)]
        ]
      ),
    ];
  }
  if (lower.contains('admission')) {
    return [
      (
        'Admissions',
        ['Step', 'Students'],
        [for (final e in d.admissionFunnel.entries) [e.key, '${e.value}']]
      ),
      (
        'Follow-up',
        fig,
        [
          ['Joined after assessment', _pc(d.admissionConversion)],
          ['Enquiries waiting too long', '${d.staleAdmissionLeads}'],
        ]
      ),
    ];
  }
  if (lower.contains('attendance')) {
    return [
      (
        'Attendance',
        ['Section', 'Students present', 'Students', 'Staff present', 'Staff'],
        [
          for (final a in d.attendanceDivisions)
            [a.label, '${a.studentsPresent}', '${a.totalStudents}', '${a.staffPresent}', '${a.totalStaff}']
        ]
      ),
      (
        'Whole school',
        fig,
        [
          ['Students present', _pc(d.studentAttendance)],
          ['Staff present', _pc(d.staffAttendance)],
          ['Periods without a teacher', '${d.substitutionGaps}'],
        ]
      ),
    ];
  }
  if (lower.contains('branch')) {
    return [
      (
        'Branches',
        ['Branch', 'Health', 'Attendance', 'Fees collected', 'Open alerts'],
        [
          for (final b in d.branches)
            [b.name, '${b.health}', _pc(b.attendance), _pc(b.collectionProgress), '${b.openAlerts}']
        ]
      ),
    ];
  }
  if (lower.contains('transport')) {
    return [
      (
        'Transport',
        fig,
        [
          ['Buses on time', _pc(d.transportOnTime)],
          ['Delayed routes', '${d.delayedRoutes}'],
          ['Safety incidents', '${d.securityIncidents}'],
        ]
      ),
    ];
  }
  if (lower.contains('audit')) {
    return [
      (
        'Requests',
        ['Request', 'Type', 'Asked by', 'Decision'],
        [
          for (final a in d.approvals) [a.title, a.type, a.submittedBy, a.status]
        ]
      ),
    ];
  }
  if (lower.contains('parent')) {
    return [
      (
        'Parent service',
        fig,
        [
          ['Urgent parent tickets', '${d.criticalParentTickets}'],
        ]
      ),
    ];
  }
  return [
    (
      'School today',
      fig,
      [
        ['Students', '${d.totalStudents}'],
        ['Staff', '${d.totalStaff}'],
        ['Students present', _pc(d.studentAttendance)],
        ['Staff present', _pc(d.staffAttendance)],
        ['Collected today', _rs(d.collectedToday)],
        ['Still to collect', _rs(d.outstandingFees)],
        ['Students who need help', '${d.academicRiskStudents}'],
        ['Delayed bus routes', '${d.delayedRoutes}'],
        ['Requests waiting', '${d.approvals.where((a) => a.status == 'Pending').length}'],
      ]
    ),
    (
      'Alerts',
      ['Alert', 'Area', 'Level'],
      [
        for (final a in d.alerts.where((a) => !a.resolved))
          [a.title, a.domain, a.severity]
      ]
    ),
  ];
}

Future<List<int>> buildLeadershipReport(
    String title, LeadershipSnapshot data) async {
  final doc = pw.Document()
    ..addPage(pw.MultiPage(
      build: (_) => [
        pw.Text(pdfText(title),
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.Text(
            '${pdfText(data.profile.schoolName)} - ${DateFormat('d MMM yyyy, h:mm a').format(DateTime.now())}'),
        pw.Text(
            'Figures are the ones shown in the app. They are sample figures until the school server is connected.',
            style: const pw.TextStyle(fontSize: 9)),
        for (final (heading, columns, rows) in leadershipReportTables(title, data)) ...[
          pw.SizedBox(height: 16),
          pw.Text(heading,
              style:
                  pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          if (rows.isEmpty)
            pw.Text('Nothing to show.')
          else
            pw.TableHelper.fromTextArray(
              headers: columns,
              data: [for (final r in rows) [for (final c in r) pdfText(c)]],
              cellStyle: const pw.TextStyle(fontSize: 9.5),
              headerStyle:
                  pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
            ),
        ],
      ],
    ));
  return doc.save();
}

Future<void> shareLeadershipReport(
    BuildContext context, String title, LeadershipSnapshot data) async {
  try {
    final bytes = await buildLeadershipReport(title, data);
    await Printing.sharePdf(
        bytes: Uint8List.fromList(bytes),
        filename:
            '${title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_')}.pdf');
  } catch (_) {
    if (context.mounted) {
      showNote(context, 'The report could not be prepared.');
    }
  }
}
