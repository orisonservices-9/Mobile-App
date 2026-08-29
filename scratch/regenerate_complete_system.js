const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const root = 'C:\\myprojects\\Mobile-App';

function getGit(filePath) {
  return execSync(`git show HEAD:${filePath}`, { cwd: root, maxBuffer: 20 * 1024 * 1024, encoding: 'utf8' });
}

const { parseAndReplaceTextStyles, cleanCode } = require('./clean_helper.js');

// 1. Regenerate Leadership and Teacher
console.log('Regenerating Leadership, Teacher, Exams, and Hall Tickets...');
execSync(`node C:\\Users\\Krishna\\.gemini\\antigravity-ide\\brain\\d1ee2028-10d1-42f9-b4fa-f0bedb5352cc\\scratch\\extract_master_theme_clean.js`, { stdio: 'inherit' });

// 2. Parent screens
console.log('Regenerating Parent screens from exact git HEAD line boundaries...');
const parentRaw = getGit('lib/src/screens/parent_pages.dart');
const pLines = parentRaw.split('\n');

const parentHeader = `import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/parent/parent_all_pages.dart';
import 'package:orison_parent_app/shared/widgets/parent_module_page.dart';

const orisonRed = AppColors.primary;
const ink = AppColors.ink;
const canvas = AppColors.canvas;
const _muted = AppColors.muted;

final money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final shortDate = DateFormat('dd MMM yyyy');
`;

// 1. DashboardPage (parent_home_screen.dart): lines 22 to 953
const homeBody = pLines.slice(21, 953).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'home', 'parent_home_screen.dart'), cleanCode(`${parentHeader}\ntypedef ParentHomeScreen = DashboardPage;\n${homeBody}\n`));

// 2. AcademicsPage (academics_screen.dart): lines 954 to 1551
const acadBody = pLines.slice(953, 1551).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'academics', 'academics_screen.dart'), cleanCode(`${parentHeader}\ntypedef AcademicsScreen = AcademicsPage;\n${acadBody}\n`));

// 3. FeesPage (fees_page.dart): lines 1552 to 2696
const feesBody = pLines.slice(1551, 2696).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'fees', 'fees_page.dart'), cleanCode(`${parentHeader}\n${feesBody}\n`));

// 4. AttendancePage (attendance_page.dart): lines 2697 to 3201
const attBody = pLines.slice(2696, 3201).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'attendance', 'attendance_page.dart'), cleanCode(`${parentHeader}\n${attBody}\n`));

// 5. HomeworkPage (homework_page.dart): lines 3202 to 3737
const hwBody = pLines.slice(3201, 3737).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'homework', 'homework_page.dart'), cleanCode(`${parentHeader}\n${hwBody}\n`));

// 6. TimetablePage (timetable_page.dart): lines 3738 to 4355
const ttBody = pLines.slice(3737, 4355).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'timetable', 'timetable_page.dart'), cleanCode(`${parentHeader}\n${ttBody}\n`));

// 7. TransportPage (transport_page.dart): lines 4356 to 5329
const trBody = pLines.slice(4355, 5329).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'transport', 'transport_page.dart'), cleanCode(`${parentHeader}\n${trBody}\n`));

// 8. NotificationsPage (notifications_page.dart): lines 5330 to 5920
const notifBody = pLines.slice(5329, 5920).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'notifications', 'notifications_page.dart'), cleanCode(`${parentHeader}\n${notifBody}\n`));

// 9. LeavePage (leave_page.dart): lines 5921 to 6533
const leaveBody = pLines.slice(5920, 6533).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'leave', 'leave_page.dart'), cleanCode(`${parentHeader}\n${leaveBody}\n`));

// 10. ProfilePage (parent_profile_screen.dart): lines 6534 to 6943
const profBody = pLines.slice(6533, 6943).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'profile', 'parent_profile_screen.dart'), cleanCode(`${parentHeader}\ntypedef ParentProfileScreen = ProfilePage;\n${profBody}\n`));

// 11. HelpDeskPage (help_desk_page.dart): lines 8394 to end
const hdBody = pLines.slice(8393).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'help_desk', 'help_desk_page.dart'), cleanCode(`${parentHeader}\n${hdBody}\n`));

// 12. home_shell.dart (HomeShell, MorePage, SettingsPage)
const homeShellRaw = getGit('lib/src/screens/home_shell.dart');
const hsLines = homeShellRaw.split('\n');

const moreBody = hsLines.slice(102, 442).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'more', 'more_page.dart'), cleanCode(`${parentHeader}\n${moreBody}\n`));

const settingsBody = hsLines.slice(442).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'settings', 'settings_page.dart'), cleanCode(`${parentHeader}\n${settingsBody}\n`));

const hsBody = hsLines.slice(7, 102).join('\n');
fs.writeFileSync(path.join(root, 'lib', 'parent', 'home', 'home_shell.dart'), cleanCode(`${parentHeader}\n${hsBody}\n`));

// 13. LoginScreen
const loginRaw = getGit('lib/src/screens/login_screen.dart')
  .replace(/\.\.\/models\/app_session\.dart/g, 'package:orison_parent_app/shared/auth/models/app_session.dart')
  .replace(/\.\.\/state\/auth_bloc\.dart/g, 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart')
  .replace(/\.\.\/school_brand\.dart/g, 'package:orison_parent_app/core/utils/brand_config.dart')
  .replace(/\.\.\/theme\.dart/g, 'package:orison_parent_app/core/theme/theme.dart');

const loginHeader = `import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/brand_config.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/shared/auth/models/app_session.dart';
import 'package:orison_parent_app/shared/widgets/app_header.dart';
`;
fs.writeFileSync(path.join(root, 'lib', 'shared', 'auth', 'login_screen.dart'), cleanCode(`${loginHeader}\n${loginRaw}\n`));

console.log('All screens cleanly regenerated with PlusJakartaSans typography!');
