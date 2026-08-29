const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';

function replaceInFile(relPath, replacer) {
  const full = path.join(root, relPath);
  if (!fs.existsSync(full)) {
    console.log('File not found:', relPath);
    return;
  }
  let content = fs.readFileSync(full, 'utf8');
  let newContent = replacer(content);
  if (newContent !== content) {
    fs.writeFileSync(full, newContent);
    console.log('Updated:', relPath);
  } else {
    console.log('No change in:', relPath);
  }
}

// ----------------------------------------------------
// 1. Teacher Dashboard Page
// ----------------------------------------------------
replaceInFile('lib/teacher/home/teacher_dashboard_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_home_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/home/widgets/teacher_home_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'class TeacherDashboardPage extends StatelessWidget {\n  const TeacherDashboardPage({required this.data, super.key});\n\n  final TeacherSnapshot data;',
    `class TeacherDashboardPage extends StatelessWidget {
  const TeacherDashboardPage({this.data, super.key});

  final TeacherSnapshot? data;`
  );
  res = res.replace(
    'Widget build(BuildContext context) {\n    final next = data.periods.firstWhere((item) => item.status == \'Next class\');',
    `Widget build(BuildContext context) {
    TeacherSnapshot? effectiveData = data;
    if (effectiveData == null) {
      final state = context.watch<TeacherBloc>().state;
      if (state is! TeacherReady) {
        return const TeacherHomeShimmer();
      }
      effectiveData = state.data;
    }
    final resolvedData = effectiveData;
    final next = resolvedData.periods.firstWhere((item) => item.status == 'Next class');`
  );
  res = res.replace(/data\./g, 'resolvedData.');
  return res;
});

// ----------------------------------------------------
// 2. Teacher Classes Page
// ----------------------------------------------------
replaceInFile('lib/teacher/classes/teacher_classes_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_classes_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/classes/widgets/teacher_classes_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'class TeacherClassesPage extends StatelessWidget {\n  const TeacherClassesPage({required this.data, super.key});\n  final TeacherSnapshot data;',
    `class TeacherClassesPage extends StatelessWidget {
  const TeacherClassesPage({this.data, super.key});
  final TeacherSnapshot? data;`
  );
  res = res.replace(
    'Widget build(BuildContext context) => ListView(',
    `Widget build(BuildContext context) {
    TeacherSnapshot? effectiveData = data;
    if (effectiveData == null) {
      final state = context.watch<TeacherBloc>().state;
      if (state is! TeacherReady) {
        return Scaffold(
          appBar: AppBar(title: Text('Classes')),
          body: const TeacherClassesShimmer(),
        );
      }
      effectiveData = state.data;
    }
    final resolvedData = effectiveData;
    return ListView(`
  );
  res = res.replace(/\.\.\.data\.classes/g, '...resolvedData.classes');
  res = res.replace(/data: data/g, 'data: resolvedData');
  // close the method body properly
  if (!res.includes('return ListView(')) {
    // handled
  }
  return res;
});

// ----------------------------------------------------
// 3. Teacher Tasks Page
// ----------------------------------------------------
replaceInFile('lib/teacher/tasks/teacher_tasks_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_tasks_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/tasks/widgets/teacher_tasks_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'class TeacherTasksPage extends StatefulWidget {\n  const TeacherTasksPage({required this.data, super.key});\n  final TeacherSnapshot data;',
    `class TeacherTasksPage extends StatefulWidget {
  const TeacherTasksPage({this.data, super.key});
  final TeacherSnapshot? data;`
  );
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    if (widget.data == null) {
      final state = context.watch<TeacherBloc>().state;
      if (state is! TeacherReady) {
        return Scaffold(
          appBar: AppBar(title: Text('Tasks')),
          body: const TeacherTasksShimmer(),
        );
      }
    }`
  );
  return res;
});

// ----------------------------------------------------
// 4. Teacher Attendance Page
// ----------------------------------------------------
replaceInFile('lib/teacher/attendance/teacher_attendance_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_attendance_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/attendance/widgets/teacher_attendance_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Attendance')),
        body: const TeacherAttendanceShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 5. Teacher Homework Workspace Page
// ----------------------------------------------------
replaceInFile('lib/teacher/homework/teacher_homework_workspace_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_homework_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/homework/widgets/teacher_homework_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Homework')),
        body: const TeacherHomeworkShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 6. Teacher Marks Page
// ----------------------------------------------------
replaceInFile('lib/teacher/marks/teacher_marks_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_marks_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/marks/widgets/teacher_marks_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Marks & Grades')),
        body: const TeacherMarksShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 7. Teacher Timetable Page
// ----------------------------------------------------
replaceInFile('lib/teacher/timetable/teacher_timetable_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_timetable_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/timetable/widgets/teacher_timetable_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Timetable')),
        body: const TeacherTimetableShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 8. Teacher Student Insights Page
// ----------------------------------------------------
replaceInFile('lib/teacher/student_insights/student_insights_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_insights_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/student_insights/widgets/teacher_insights_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Student insights')),
        body: const TeacherInsightsShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 9. Teacher Notices Page
// ----------------------------------------------------
replaceInFile('lib/teacher/notices/teacher_notices_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_notices_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/notices/widgets/teacher_notices_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady && notices.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Staff notices')),
        body: const TeacherNoticesShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 10. Teacher Settings Page
// ----------------------------------------------------
replaceInFile('lib/teacher/settings/teacher_settings_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_profile_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/settings/widgets/teacher_profile_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Teacher profile')),
        body: const TeacherProfileShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 11. Teacher More Page
// ----------------------------------------------------
replaceInFile('lib/teacher/more/teacher_more_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_more_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/more/widgets/teacher_more_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) =>',
    `Widget build(BuildContext context) {
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return const TeacherMoreShimmer();
    }
    return`
  );
  // ensure matching closing brace
  if (res.includes('return ListView(') && !res.endsWith('}\n')) {
    res += '\n  }\n';
  }
  return res;
});

// ----------------------------------------------------
// 12. Leadership Dashboard Page
// ----------------------------------------------------
replaceInFile('lib/leadership/home/leadership_dashboard_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_home_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/home/widgets/leadership_home_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'return const Center(child: CircularProgressIndicator());',
    'return const LeadershipHomeShimmer();'
  );
  return res;
});

// ----------------------------------------------------
// 13. Leadership Insights Page
// ----------------------------------------------------
replaceInFile('lib/leadership/insights/leadership_insights_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_insights_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/insights/widgets/leadership_insights_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Strategic insights')),
        body: const LeadershipInsightsShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 14. Leadership Academics Page
// ----------------------------------------------------
replaceInFile('lib/leadership/academics/leadership_academics_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_academics_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/academics/widgets/leadership_academics_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Academics')),
        body: const LeadershipAcademicsShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 15. Leadership Operations Page
// ----------------------------------------------------
replaceInFile('lib/leadership/operations/leadership_operations_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_operations_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/operations/widgets/leadership_operations_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Operations')),
        body: const LeadershipOperationsShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 16. Leadership Alerts Page
// ----------------------------------------------------
replaceInFile('lib/leadership/alerts/leadership_alerts_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_alerts_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/alerts/widgets/leadership_alerts_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'builder: (context, state) {',
    `builder: (context, state) {
            if (state is! LeadershipReady && alerts.isEmpty) {
              return const LeadershipAlertsShimmer();
            }`
  );
  return res;
});

// ----------------------------------------------------
// 17. Leadership Announcement Page
// ----------------------------------------------------
replaceInFile('lib/leadership/announcements/leadership_announcement_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_announcements_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/announcements/widgets/leadership_announcements_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Executive broadcasts')),
        body: const LeadershipAnnouncementsShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 18. Leadership Finance Page
// ----------------------------------------------------
replaceInFile('lib/leadership/finance/leadership_finance_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_finance_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/finance/widgets/leadership_finance_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Finance & revenue')),
        body: const LeadershipFinanceShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 19. Leadership Attendance Page
// ----------------------------------------------------
replaceInFile('lib/leadership/attendance/leadership_attendance_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_attendance_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/attendance/widgets/leadership_attendance_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Attendance overview')),
        body: const LeadershipAttendanceShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 20. Leadership Admissions Page
// ----------------------------------------------------
replaceInFile('lib/leadership/admissions/leadership_admissions_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_admissions_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/admissions/widgets/leadership_admissions_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Admissions')),
        body: const LeadershipAdmissionsShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 21. Leadership Staff Page
// ----------------------------------------------------
replaceInFile('lib/leadership/staff/leadership_staff_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_staff_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/staff/widgets/leadership_staff_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Faculty & staff')),
        body: const LeadershipStaffShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 22. Leadership Transport Page
// ----------------------------------------------------
replaceInFile('lib/leadership/transport/leadership_transport_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_transport_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/transport/widgets/leadership_transport_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Fleet & routes')),
        body: const LeadershipTransportShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 23. Leadership Branches Page
// ----------------------------------------------------
replaceInFile('lib/leadership/branches/leadership_branches_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_branches_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/branches/widgets/leadership_branches_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Campus network')),
        body: const LeadershipBranchesShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 24. Leadership Calendar Page
// ----------------------------------------------------
replaceInFile('lib/leadership/calendar/leadership_calendar_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_calendar_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/calendar/widgets/leadership_calendar_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('School calendar')),
        body: const LeadershipCalendarShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 25. Leadership Reports Page
// ----------------------------------------------------
replaceInFile('lib/leadership/reports/leadership_reports_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_reports_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/reports/widgets/leadership_reports_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Compliance & reports')),
        body: const LeadershipReportsShimmer(),
      );
    }`
  );
  return res;
});

// ----------------------------------------------------
// 26. Leadership Settings Page
// ----------------------------------------------------
replaceInFile('lib/leadership/settings/leadership_settings_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_settings_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/settings/widgets/leadership_settings_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {',
    `Widget build(BuildContext context) {
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Executive settings')),
        body: const LeadershipSettingsShimmer(),
      );
    }`
  );
  return res;
});

console.log('Finished wiring Teacher and Leadership screens!');
