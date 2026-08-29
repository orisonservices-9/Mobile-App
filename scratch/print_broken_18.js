const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';

const files = [
  'lib/leadership/academics/widgets/performance_card.dart',
  'lib/leadership/approvals/widgets/approval_card.dart',
  'lib/leadership/core/widgets/leadership_ui_helpers.dart',
  'lib/leadership/home/widgets/metric_card.dart',
  'lib/leadership/insights/widgets/insight_card.dart',
  'lib/parent/academics/academics_screen.dart',
  'lib/parent/attendance/widgets/attendance_card.dart',
  'lib/parent/fees/widgets/fee_summary_card.dart',
  'lib/parent/home/parent_home_screen.dart',
  'lib/parent/home/widgets/quick_action_card.dart',
  'lib/parent/home/widgets/student_card.dart',
  'lib/parent/notifications/widgets/notice_card.dart',
  'lib/parent/profile/parent_profile_screen.dart',
  'lib/teacher/classes/widgets/class_card.dart',
  'lib/teacher/core/widgets/teacher_ui_helpers.dart',
  'lib/teacher/home/widgets/teacher_quick_action.dart',
  'lib/teacher/student_insights/widgets/student_card.dart',
  'lib/teacher/tasks/widgets/task_card.dart'
];

files.forEach(f => {
  const full = path.join(root, f);
  if (!fs.existsSync(full)) return;
  const lines = fs.readFileSync(full, 'utf8').split('\n');
  console.log('=== ' + f + ' ===');
  lines.forEach((l, i) => {
    if (l.includes('TextStyleHelper.instance.') && (l.includes('..') || l.endsWith('instance.') || l.includes('instance.,') || l.includes('instance.)'))) {
      console.log(`${i+1}: ${l.trim()}`);
    }
  });
});
