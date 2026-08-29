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
// 1. Parent Home Shell
// ----------------------------------------------------
replaceInFile('lib/parent/home/home_shell.dart', c => {
  let res = c;
  if (!res.includes('parent_home_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/home/widgets/parent_home_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'return const Scaffold(\n                body: Center(child: CircularProgressIndicator()));',
    'return const Scaffold(\n                body: ParentHomeShimmer());'
  );
  return res;
});

// ----------------------------------------------------
// 2. Parent Academics Screen
// ----------------------------------------------------
replaceInFile('lib/parent/academics/academics_screen.dart', c => {
  let res = c;
  if (!res.includes('academics_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/academics/widgets/academics_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {\n        final s = state as ParentReady;',
    'BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {\n        if (state is! ParentReady) {\n          return const AcademicsShimmer();\n        }\n        final s = state;'
  );
  return res;
});

// ----------------------------------------------------
// 3. Parent Fees Page
// ----------------------------------------------------
replaceInFile('lib/parent/fees/fees_page.dart', c => {
  let res = c;
  if (!res.includes('fees_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/fees/widgets/fees_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {\n        final s = state as ParentReady;',
    'BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {\n        if (state is! ParentReady) {\n          return const FeesShimmer();\n        }\n        final s = state;'
  );
  return res;
});

// ----------------------------------------------------
// 4. Parent Attendance Page
// ----------------------------------------------------
replaceInFile('lib/parent/attendance/attendance_page.dart', c => {
  let res = c;
  if (!res.includes('attendance_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/attendance/widgets/attendance_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final state = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Attendance')),
        body: const AttendanceShimmer(),
      );
    }
    final state = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 5. Parent Homework Page
// ----------------------------------------------------
replaceInFile('lib/parent/homework/homework_page.dart', c => {
  let res = c;
  if (!res.includes('homework_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/homework/widgets/homework_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Homework')),
        body: const HomeworkShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 6. Parent Timetable Page
// ----------------------------------------------------
replaceInFile('lib/parent/timetable/timetable_page.dart', c => {
  let res = c;
  if (!res.includes('timetable_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/timetable/widgets/timetable_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Timetable')),
        body: const TimetableShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 7. Parent Transport Page
// ----------------------------------------------------
replaceInFile('lib/parent/transport/transport_page.dart', c => {
  let res = c;
  if (!res.includes('transport_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/transport/widgets/transport_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Transport')),
        body: const TransportShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 8. Parent Notifications Page
// ----------------------------------------------------
replaceInFile('lib/parent/notifications/notifications_page.dart', c => {
  let res = c;
  if (!res.includes('notifications_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/notifications/widgets/notifications_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('School notices')),
        body: const NotificationsShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 9. Parent Leave Page
// ----------------------------------------------------
replaceInFile('lib/parent/leave/leave_page.dart', c => {
  let res = c;
  if (!res.includes('leave_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/leave/widgets/leave_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Leave requests')),
        body: const LeaveShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 10. Parent Profile Screen
// ----------------------------------------------------
replaceInFile('lib/parent/profile/parent_profile_screen.dart', c => {
  let res = c;
  if (!res.includes('profile_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/profile/widgets/profile_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Student profile')),
        body: const ProfileShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 11. Parent Exams Page
// ----------------------------------------------------
replaceInFile('lib/parent/exams/exams_page.dart', c => {
  let res = c;
  if (!res.includes('exams_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/exams/widgets/exams_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {\n    final term1 =',
    `Widget build(BuildContext context) {
    final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Examination schedules')),
        body: const ExamsShimmer(),
      );
    }
    final term1 =`
  );
  return res;
});

// ----------------------------------------------------
// 12. Parent Exam Comparison Page
// ----------------------------------------------------
replaceInFile('lib/parent/exam_comparison/exam_comparison_page.dart', c => {
  let res = c;
  if (!res.includes('exam_comparison_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/exam_comparison/widgets/exam_comparison_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'Widget build(BuildContext context) {\n    final term1 = completedParentExams.first;',
    `Widget build(BuildContext context) {
    final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Exam comparison')),
        body: const ExamComparisonShimmer(),
      );
    }
    final term1 = completedParentExams.first;`
  );
  return res;
});

// ----------------------------------------------------
// 13. Parent Hall Tickets Page
// ----------------------------------------------------
replaceInFile('lib/parent/hall_tickets/hall_tickets_page.dart', c => {
  let res = c;
  if (!res.includes('hall_tickets_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/hall_tickets/widgets/hall_tickets_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final state = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Hall ticket')),
        body: const HallTicketsShimmer(),
      );
    }
    final state = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 14. Parent Help Desk Page
// ----------------------------------------------------
replaceInFile('lib/parent/help_desk/help_desk_page.dart', c => {
  let res = c;
  if (!res.includes('helpdesk_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/help_desk/widgets/helpdesk_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Help desk & support')),
        body: const HelpdeskShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 15. Parent More Page
// ----------------------------------------------------
replaceInFile('lib/parent/more/more_page.dart', c => {
  let res = c;
  if (!res.includes('more_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/more/widgets/more_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {\n        final ready = state as ParentReady;',
    'BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {\n        if (state is! ParentReady) {\n          return const MoreShimmer();\n        }\n        final ready = state;'
  );
  return res;
});

// ----------------------------------------------------
// 16. Parent Settings Page
// ----------------------------------------------------
replaceInFile('lib/parent/settings/settings_page.dart', c => {
  let res = c;
  if (!res.includes('parent_settings_shimmer.dart')) {
    res = `import 'package:orison_parent_app/parent/settings/widgets/parent_settings_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'final ready = context.watch<ParentBloc>().state as ParentReady;',
    `final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Settings')),
        body: const ParentSettingsShimmer(),
      );
    }
    final ready = parentState;`
  );
  return res;
});

// ----------------------------------------------------
// 17. Teacher Home Shell
// ----------------------------------------------------
replaceInFile('lib/teacher/home/teacher_home_shell.dart', c => {
  let res = c;
  if (!res.includes('teacher_home_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/home/widgets/teacher_home_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'if (state is TeacherInitial || state is TeacherLoading) {\n            return const Scaffold(\n              body: Center(child: CircularProgressIndicator()),\n            );\n          }',
    'if (state is TeacherInitial || state is TeacherLoading) {\n            return const Scaffold(\n              body: TeacherHomeShimmer(),\n            );\n          }'
  );
  return res;
});

// ----------------------------------------------------
// 18. Teacher Leave Page
// ----------------------------------------------------
replaceInFile('lib/teacher/leave/teacher_leave_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_leave_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/leave/widgets/teacher_leave_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'if (state is! TeacherReady) {\n          return const Scaffold(\n              body: Center(child: CircularProgressIndicator()));\n        }',
    'if (state is! TeacherReady) {\n          return const Scaffold(\n              body: TeacherLeaveShimmer());\n        }'
  );
  return res;
});

// ----------------------------------------------------
// 19. Teacher Lesson Plans Page
// ----------------------------------------------------
replaceInFile('lib/teacher/lesson_plans/teacher_lesson_plans_page.dart', c => {
  let res = c;
  if (!res.includes('teacher_lesson_plans_shimmer.dart')) {
    res = `import 'package:orison_parent_app/teacher/lesson_plans/widgets/teacher_lesson_plans_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'if (state is! TeacherReady) {\n          return const Scaffold(\n              body: Center(child: CircularProgressIndicator()));\n        }',
    'if (state is! TeacherReady) {\n          return const Scaffold(\n              body: TeacherLessonPlansShimmer());\n        }'
  );
  return res;
});

// ----------------------------------------------------
// 20. Leadership Home Shell
// ----------------------------------------------------
replaceInFile('lib/leadership/home/leadership_home_shell.dart', c => {
  let res = c;
  if (!res.includes('leadership_home_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/home/widgets/leadership_home_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'if (state is LeadershipInitial || state is LeadershipLoading) {\n            return const Scaffold(\n                body: Center(child: CircularProgressIndicator()));\n          }',
    'if (state is LeadershipInitial || state is LeadershipLoading) {\n            return const Scaffold(\n                body: LeadershipHomeShimmer());\n          }'
  );
  return res;
});

// ----------------------------------------------------
// 21. Leadership Approvals Page
// ----------------------------------------------------
replaceInFile('lib/leadership/approvals/leadership_approvals_page.dart', c => {
  let res = c;
  if (!res.includes('leadership_approvals_shimmer.dart')) {
    res = `import 'package:orison_parent_app/leadership/approvals/widgets/leadership_approvals_shimmer.dart';\n` + res;
  }
  res = res.replace(
    'if (state is! LeadershipReady) {\n          return Center(child: CircularProgressIndicator());\n        }',
    'if (state is! LeadershipReady) {\n          return const LeadershipApprovalsShimmer();\n        }'
  );
  return res;
});

console.log('All screen shimmers wired successfully!');
