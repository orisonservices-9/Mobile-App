import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orison_parent_app/src/data/orison_repository.dart';
import 'package:orison_parent_app/src/models/saved_record.dart';
import 'package:orison_parent_app/src/models/teacher_models.dart';
import 'package:orison_parent_app/src/screens/leadership_home_shell.dart';
import 'package:orison_parent_app/src/screens/parent_pages.dart';
import 'package:orison_parent_app/src/screens/teacher_home_shell.dart';
import 'package:orison_parent_app/src/screens/teacher_management_pages.dart';
import 'package:orison_parent_app/src/screens/director_control_pages.dart';
import 'package:orison_parent_app/src/services/app_settings.dart';
import 'package:orison_parent_app/src/services/leadership_report.dart';
import 'package:orison_parent_app/src/services/offline_service.dart';
import 'package:orison_parent_app/src/state/parent_bloc.dart';
import 'package:orison_parent_app/src/state/teacher_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _class = 'class-11-b-physics';
const _child = 'EP-2024-0812';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // The test font is twice as wide as a phone's font; use the real one so only true overflows are reported.
  setUpAll(() async {
    final fonts = Directory(
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts');
    final loader = FontLoader('Roboto');
    for (final name in ['Regular', 'Medium', 'Bold', 'Black']) {
      loader.addFont(File('${fonts.path}/Roboto-$name.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)));
    }
    await loader.load();
  });

  group('attendance', () {
    test('only the choices the server accepts are offered', () {
      expect(kAttendanceStatuses, ['Present', 'Absent', 'Late', 'Leave']);
    });

    test('Leave is accepted only with approved leave for that day', () async {
      final repo = DemoOrisonRepository();
      Future<bool> send(DateTime day) => repo.submitTeacherAttendance(
          classId: _class, date: day, statuses: {_child: 'Leave'});
      expect(await send(DateTime(2026, 8, 3)), isTrue); // approved
      expect(await send(DateTime(2026, 8, 28)), isFalse); // only waiting
      expect(await repo.loadStudentsOnApprovedLeave(_class, DateTime(2026, 8, 4)),
          {_child});
    });
  });

  group('attendance saved without internet', () {
    Future<OfflineService> start(List<Map<String, Object?>> waiting) async {
      SharedPreferences.setMockInitialValues(
          {'offline_outbox': jsonEncode(waiting)});
      await AppSettings.load();
      await OfflineService.start(DemoOrisonRepository());
      addTearDown(OfflineService.instance.dispose);
      return OfflineService.instance;
    }

    Map<String, Object?> item(String classId) => {
          'type': 'attendance',
          'classId': classId,
          'date': DateTime(2026, 8, 19).toIso8601String(),
          'statuses': {_child: 'Present'},
        };

    test('is kept and reported when the school refuses it', () async {
      final service = await start([item('not-my-class'), item(_class)]);
      await service.sync();
      expect(service.pending.value, 0);
      expect(service.refused.value, 1);
      await service.sync(); // still there after another try
      expect(service.refused.value, 1);
      await service.clearAttendance('not-my-class', DateTime(2026, 8, 19));
      expect(service.refused.value, 0);
    });
  });

  group('leave', () {
    test('half day, overlap and wrong dates follow the server rules', () async {
      final repo = DemoOrisonRepository();
      Future<dynamic> ask(DateTime from, DateTime to, String duration) =>
          repo.applyLeave(
              studentId: _child,
              from: from,
              to: to,
              type: 'Sick leave',
              description: '',
              duration: duration);
      final d = DateTime(2027, 1, 5);
      expect((await ask(d, d, 'First Half')).daysLabel, 'Half day · first half');
      await expectLater(ask(d, d, 'Full Day'), throwsStateError);
      await expectLater(
          ask(DateTime(2027, 2, 1), DateTime(2027, 2, 2), 'First Half'),
          throwsStateError);
    });

    test('only a waiting request can be cancelled', () async {
      final repo = DemoOrisonRepository();
      final done = await repo.cancelLeave(
          studentId: _child, leaveId: 'leave-2026-03');
      expect(done.status, 'Cancelled');
      await expectLater(
          repo.cancelLeave(studentId: _child, leaveId: 'leave-2026-02'),
          throwsStateError);
    });

    test('a rejection needs a reason', () async {
      final repo = DemoOrisonRepository();
      await expectLater(
          repo.decideStudentLeave('leave-2026-03', 'Rejected'), throwsStateError);
      final done = await repo.decideStudentLeave('leave-2026-03', 'Rejected',
          note: 'Exam on that day');
      expect(done.reviewNote, 'Exam on that day');
    });
  });

  group('marks', () {
    MarksSheet sheet(MarkEntry e, {int w = 70, int p = 30}) => MarksSheet(
        classId: _class,
        assessment: 'Term I',
        subject: 'Physics',
        maxWritten: w,
        maxPractical: p,
        entries: {'a': e});

    test('missing and too-high marks are stopped', () {
      expect(sheet(const MarkEntry()).problemWith(['a'], complete: false), null);
      expect(sheet(const MarkEntry()).problemWith(['a'], complete: true),
          isNotNull);
      expect(
          sheet(const MarkEntry(written: 71, practical: 1))
              .problemWith(['a'], complete: false),
          isNotNull);
      expect(
          sheet(const MarkEntry(status: 'Absent'))
              .problemWith(['a'], complete: true),
          null);
    });

    test('percentages and grades match the server', () {
      expect(sheet(const MarkEntry(written: 18), w: 40, p: 0).percentFor('a'), 45);
      expect([95, 80, 70, 60, 45, 39].map(gradeFor),
          ['A+', 'A', 'B+', 'B', 'C', 'F']);
    });

    test('stay after the app restarts, and lock when finished', () async {
      final draft = sheet(const MarkEntry(written: 50, practical: 20));
      await DemoOrisonRepository().saveMarksSheet(draft);
      final again = DemoOrisonRepository();
      final found = await again.loadMarksSheet(_class, 'Term I', 'Physics');
      expect(found!.entries, draft.entries);
      await again.saveMarksSheet(draft.copyWith(status: 'Submitted'));
      await expectLater(again.saveMarksSheet(draft), throwsStateError);
    });
  });

  test('notes stay after the app restarts', () async {
    await DemoOrisonRepository()
        .saveRecord(area: 'x', title: ' One ', details: 'Two');
    final rows = await DemoOrisonRepository().loadSavedRecords('x');
    expect(rows.single.title, 'One');
    expect(await DemoOrisonRepository().loadSavedRecords('y'), isEmpty);
  });

  test('every Director report makes a PDF with figures', () async {
    final data = await DemoOrisonRepository().loadLeadershipHome('DIR-001');
    for (final title in [
      'Daily school health brief', 'Academic performance report', 'Fee collection report', //
      'Admission conversion report', 'Staff attendance & leave', 'Branch performance pack', //
      'Transport safety report', 'Parent service & SLA report', 'Leadership decision audit', //
      'Fee collection & ageing', 'Attendance compliance', 'Decision audit',
    ]) {
      expect(leadershipReportTables(title, data).first.$3, isNotEmpty,
          reason: title);
      final bytes = await buildLeadershipReport(title, data);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF', reason: title);
    }
  });

  group('screens', () {
    Future<void> show(WidgetTester tester, Widget page,
        {List<BlocProvider> blocs = const [],
        OrisonRepository? repo,
        Size size = const Size(360, 800)}) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      Widget child = MaterialApp(home: page);
      if (blocs.isNotEmpty) {
        child = MultiBlocProvider(providers: blocs, child: child);
      }
      await tester.pumpWidget(RepositoryProvider<OrisonRepository>.value(
          value: repo ?? DemoOrisonRepository(), child: child));
      await tester.pumpAndSettle();
    }

    for (final size in const [Size(320, 640), Size(390, 844)]) {
      testWidgets('open without layout errors at ${size.width.toInt()}',
          (tester) async {
        final repo = DemoOrisonRepository();
        final (teacher, director) = (await tester.runAsync(() async => (
              await repo.loadTeacherHome('TCH-001'),
              await repo.loadLeadershipHome('DIR-001')
            )))!;
        final bloc = TeacherBloc(repo);
        for (final page in <Widget>[
          TeacherGradebookPage(data: teacher),
          TeacherInterventionsPage(data: teacher),
          const TeacherHelpDeskPage(),
          TeacherOperationsHubPage(
              kind: 'Behaviour & discipline', students: teacher.students),
          const TeacherOperationsHubPage(kind: 'Resource library'),
          const TeacherOperationsHubPage(kind: 'School duties'),
          const TeacherOperationsHubPage(kind: 'Professional development'),
          const TeacherOperationsHubPage(kind: 'Teacher analytics'),
          TeacherAttendancePage(data: teacher),
          DirectorActionCentrePage(data: director),
          const DirectorAdmissionsCrmPage(),
          const DirectorAttendanceCompliancePage(),
          DirectorReportsGovernancePage(data: director),
          DirectorCalendarWorkspacePage(events: director.events),
          LeadershipStaffPage(data: director),
          LeadershipReportsPage(data: director),
          const LeadershipServiceEscalationsPage(),
        ]) {
          await tester.pumpWidget(const SizedBox());
          await show(tester, page,
              repo: repo, size: size, blocs: [BlocProvider<TeacherBloc>.value(value: bloc)]);
          expect(tester.takeException(), isNull, reason: '$page');
          final list = find.byType(Scrollable).first;
          await tester.drag(list, const Offset(0, -3000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$page scrolled');
        }
      });
    }

    testWidgets('a teacher saves a behaviour note', (tester) async {
      final repo = DemoOrisonRepository();
      final teacher = (await tester
          .runAsync(() => repo.loadTeacherHome('TCH-001')))!;
      await show(
          tester,
          TeacherOperationsHubPage(
              kind: 'Behaviour & discipline', students: teacher.students),
          repo: repo);
      await tester.tap(find.text('Positive recognition'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save')); // nothing filled in yet
      await tester.pumpAndSettle();
      expect(find.textContaining('please choose one'), findsOneWidget);
      await tester.tap(find.text('Student'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('(roll').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Helped a classmate');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Helped a classmate'), findsOneWidget);
      expect(find.text('Your notes (1)'), findsOneWidget);
    });

    testWidgets('marks typed in the gradebook are really saved',
        (tester) async {
      final repo = DemoOrisonRepository();
      final teacher = (await tester
          .runAsync(() => repo.loadTeacherHome('TCH-001')))!;
      await show(tester, TeacherGradebookPage(data: teacher),
          repo: repo, size: const Size(390, 2400));
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Written /70').first, '95');
      await tester.pumpAndSettle();
      expect(find.text('More than 70'), findsOneWidget);
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(find.text('Some marks are more than the maximum.'), findsOneWidget);
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Written /70').first, '55');
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      final c = teacher.classes.first;
      final saved = await repo.loadMarksSheet(c.id, 'Unit Test III', c.subject);
      expect(saved!.entries.values.single.written, 55);
    });

    testWidgets('a parent cancels a waiting leave request', (tester) async {
      final repo = DemoOrisonRepository();
      final bloc = ParentBloc(repo);
      bloc.add(ParentLoaded());
      await tester.pump(const Duration(seconds: 3));
      expect(bloc.state, isA<ParentReady>());
      await show(tester, const LeavePage(),
          repo: repo,
          size: const Size(390, 2400),
          blocs: [BlocProvider<ParentBloc>.value(value: bloc)]);
      await tester.tap(find.text('Cancel request'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel request').last);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('CANCELLED'), findsOneWidget);
      expect(find.text('Cancel request'), findsNothing);
    });
  });
}
