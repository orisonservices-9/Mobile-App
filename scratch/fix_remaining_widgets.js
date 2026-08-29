const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';

// 1. lib/leadership/academics/widgets/performance_card.dart
let f = path.join(root, 'lib/leadership/academics/widgets/performance_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(color: color),')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),');
  fs.writeFileSync(f, c);
}

// 2. lib/leadership/approvals/widgets/approval_card.dart
f = path.join(root, 'lib/leadership/approvals/widgets/approval_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body13BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body11RegularPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: color),');
  fs.writeFileSync(f, c);
}

// 3. lib/leadership/core/widgets/leadership_ui_helpers.dart
f = path.join(root, 'lib/leadership/core/widgets/leadership_ui_helpers.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace(/style:\s*TextStyleHelper\.instance\.\.copyWith\(color:\s*color\)/g, 'style: TextStyleHelper.instance.body9_5ExtraBoldPlusJakartaSans.copyWith(color: color)')
    .replace(/style:\s*TextStyleHelper\.instance\.,/g, 'style: TextStyleHelper.instance.body14_5BlackPlusJakartaSans,')
    .replace(/style:\s*TextStyleHelper\.instance\.\.copyWith\(color:\s*muted\)/g, 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: muted)');
  fs.writeFileSync(f, c);
}

// 4. lib/leadership/home/widgets/metric_card.dart
f = path.join(root, 'lib/leadership/home/widgets/metric_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(color: color),')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),');
  fs.writeFileSync(f, c);
}

// 5. lib/leadership/insights/widgets/insight_card.dart
f = path.join(root, 'lib/leadership/insights/widgets/insight_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: color),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),');
  fs.writeFileSync(f, c);
}

// 6. lib/teacher/classes/widgets/class_card.dart
f = path.join(root, 'lib/teacher/classes/widgets/class_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: color),');
  fs.writeFileSync(f, c);
}

// 7. lib/teacher/core/widgets/teacher_ui_helpers.dart
f = path.join(root, 'lib/teacher/core/widgets/teacher_ui_helpers.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: color),')
    .replace('style: TextStyleHelper.instance..copyWith(color: royal, letterSpacing: .7),', 'style: TextStyleHelper.instance.body9_5BlackPlusJakartaSans.copyWith(color: royal, letterSpacing: .7),')
    .replace('style: TextStyleHelper.instance.),', 'style: TextStyleHelper.instance.title18BlackPlusJakartaSans),')
    .replace('style: TextStyleHelper.instance..copyWith(color: muted)),', 'style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: muted)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),')
    .replace('style: TextStyleHelper.instance..copyWith(color: accentColor),', 'style: TextStyleHelper.instance.body10_5BoldPlusJakartaSans.copyWith(color: accentColor),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF1B2337)),', 'style: TextStyleHelper.instance.body13BoldPlusJakartaSans.copyWith(color: Color(0xFF1B2337)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF6B778D)),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF6B778D)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF1B2337)),', 'style: TextStyleHelper.instance.body13BoldPlusJakartaSans.copyWith(color: Color(0xFF1B2337)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF6B778D)),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF6B778D)),');
  fs.writeFileSync(f, c);
}

// 8. lib/teacher/home/widgets/teacher_quick_action.dart
f = path.join(root, 'lib/teacher/home/widgets/teacher_quick_action.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(height: 1.15, color: Color(0xFF1A1F36), letterSpacing: 0.1),', 'style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans.copyWith(height: 1.15, color: Color(0xFF1A1F36), letterSpacing: 0.1),');
  fs.writeFileSync(f, c);
}

// 9. lib/teacher/student_insights/widgets/student_card.dart
f = path.join(root, 'lib/teacher/student_insights/widgets/student_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.muted),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.muted),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: scoreColor),', 'style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans.copyWith(color: scoreColor),')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),');
  fs.writeFileSync(f, c);
}

// 10. lib/teacher/tasks/widgets/task_card.dart
f = path.join(root, 'lib/teacher/tasks/widgets/task_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white),', 'style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white),', 'style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFFBCC8DE)),', 'style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFFBCC8DE)),');
  fs.writeFileSync(f, c);
}

// 11. lib/parent/attendance/widgets/attendance_card.dart
f = path.join(root, 'lib/parent/attendance/widgets/attendance_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.black54),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.black54),');
  fs.writeFileSync(f, c);
}

// 12. lib/parent/fees/widgets/fee_summary_card.dart
f = path.join(root, 'lib/parent/fees/widgets/fee_summary_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white70, letterSpacing: 1),', 'style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white70, letterSpacing: 1),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white),', 'style: TextStyleHelper.instance.title22BlackPlusJakartaSans.copyWith(color: Colors.white),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white, height: 1),', 'style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white, height: 1),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white54)),', 'style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white54)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white),', 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans.copyWith(color: Colors.white),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BlackPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.grey.shade600),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600),')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF64748B)),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF64748B)),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF94A3B8)),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8)),');
  fs.writeFileSync(f, c);
}

// 13. lib/parent/home/widgets/quick_action_card.dart
f = path.join(root, 'lib/parent/home/widgets/quick_action_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: const Color(0xFF1A1F36), letterSpacing: 0.1),', 'style: TextStyleHelper.instance.body12BoldPlusJakartaSans.copyWith(color: const Color(0xFF1A1F36), letterSpacing: 0.1),');
  fs.writeFileSync(f, c);
}

// 14. lib/parent/home/widgets/student_card.dart
f = path.join(root, 'lib/parent/home/widgets/student_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance.,', 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans,')
    .replace('style: TextStyleHelper.instance..copyWith(color: AppColors.primary),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.primary),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white),', 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans.copyWith(color: Colors.white),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white60),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white60),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white, letterSpacing: .7),', 'style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: Colors.white, letterSpacing: .7),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white54, letterSpacing: 1.1),', 'style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Colors.white54, letterSpacing: 1.1),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white, height: 1.1, letterSpacing: -.6),', 'style: TextStyleHelper.instance.title22BlackPlusJakartaSans.copyWith(color: Colors.white, height: 1.1, letterSpacing: -.6),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white),', 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans.copyWith(color: Colors.white),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Colors.white54),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white54),');
  fs.writeFileSync(f, c);
}

// 15. lib/parent/notifications/widgets/notice_card.dart
f = path.join(root, 'lib/parent/notifications/widgets/notice_card.dart');
if (fs.existsSync(f)) {
  let c = fs.readFileSync(f, 'utf8')
    .replace('style: TextStyleHelper.instance..copyWith(color: color, letterSpacing: .7),', 'style: TextStyleHelper.instance.body9_5BoldPlusJakartaSans.copyWith(color: color, letterSpacing: .7),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFFD14A45)),', 'style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFFD14A45)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF94A3B8)),', 'style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF20242C), height: 1.25),', 'style: TextStyleHelper.instance.body13BoldPlusJakartaSans.copyWith(color: Color(0xFF20242C), height: 1.25),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF64748B), height: 1.45),', 'style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.45),')
    .replace('style: TextStyleHelper.instance..copyWith(color: Color(0xFF64748B)),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),')
    .replace('style: TextStyleHelper.instance..copyWith(color: color),', 'style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),');
  fs.writeFileSync(f, c);
}

// 16. lib/parent/home/parent_home_screen.dart
// 17. lib/parent/academics/academics_screen.dart
// 18. lib/parent/profile/parent_profile_screen.dart
const parentScreens = [
  'lib/parent/home/parent_home_screen.dart',
  'lib/parent/academics/academics_screen.dart',
  'lib/parent/profile/parent_profile_screen.dart'
];

parentScreens.forEach(ps => {
  const pPath = path.join(root, ps);
  if (!fs.existsSync(pPath)) return;
  let code = fs.readFileSync(pPath, 'utf8');
  code = code.replace(/style:\s*TextStyleHelper\.instance\.\.copyWith/g, 'style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith');
  code = code.replace(/style:\s*TextStyleHelper\.instance\.,/g, 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans,');
  code = code.replace(/style:\s*TextStyleHelper\.instance\.\)/g, 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans)');
  code = code.replace(/style:\s*TextStyleHelper\.instance\.;/g, 'style: TextStyleHelper.instance.body14BoldPlusJakartaSans;');
  code = code.replace(/TextStyleHelper\.instance\.\.copyWith/g, 'TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith');
  code = code.replace(/TextStyleHelper\.instance\.\)/g, 'TextStyleHelper.instance.body14BoldPlusJakartaSans)');
  fs.writeFileSync(pPath, code);
});

console.log('Fixed all broken widgets!');
