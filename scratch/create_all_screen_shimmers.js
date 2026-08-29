const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';

function ensureDir(dir) {
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
}

// ==========================================
// PARENT MODULE MISSING SHIMMERS
// ==========================================

// 1. NotificationsShimmer
const parentNotifDir = path.join(root, 'lib', 'parent', 'notifications', 'widgets');
ensureDir(parentNotifDir);
fs.writeFileSync(path.join(parentNotifDir, 'notifications_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class NotificationsShimmer extends StatelessWidget {
  const NotificationsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Spotlight banner
          const ShimmerCard(
            height: 140,
            borderRadius: AppDimensions.radiusXxl,
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          // Filter chips row
          Row(
            children: List.generate(4, (index) => Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ShimmerBox(
                width: 70,
                height: 32,
                borderRadius: AppDimensions.borderRadiusFull,
              ),
            )),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          // Notice cards
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: ShimmerCard(
              height: 110,
              borderRadius: AppDimensions.radiusXl,
            ),
          )),
        ],
      ),
    );
  }
}
`);

// 2. ExamComparisonShimmer
const parentExamCompDir = path.join(root, 'lib', 'parent', 'exam_comparison', 'widgets');
ensureDir(parentExamCompDir);
fs.writeFileSync(path.join(parentExamCompDir, 'exam_comparison_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class ExamComparisonShimmer extends StatelessWidget {
  const ExamComparisonShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerSection(titleWidth: 160, subtitleWidth: 220),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: const [
              Expanded(child: ShimmerBox(height: 48, borderRadius: AppDimensions.borderRadiusMd)),
              SizedBox(width: AppDimensions.spacingMd),
              Expanded(child: ShimmerBox(height: 48, borderRadius: AppDimensions.borderRadiusMd)),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          // Chart placeholder
          const ShimmerCard(
            height: 220,
            borderRadius: AppDimensions.radiusXl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          // Subject comparison table rows
          ...List.generate(5, (index) => const ShimmerListTile(
            leadingSize: 36,
            titleWidth: 110,
            subtitleWidth: 70,
            trailingWidth: 40,
          )),
        ],
      ),
    );
  }
}
`);

// 3. HallTicketsShimmer
const parentHallDir = path.join(root, 'lib', 'parent', 'hall_tickets', 'widgets');
ensureDir(parentHallDir);
fs.writeFileSync(path.join(parentHallDir, 'hall_tickets_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class HallTicketsShimmer extends StatelessWidget {
  const HallTicketsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(
            height: 260,
            borderRadius: AppDimensions.radiusXxl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          const ShimmerSection(titleWidth: 140, subtitleWidth: 200),
          const SizedBox(height: AppDimensions.spacingMd),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
            child: ShimmerCard(
              height: 70,
              borderRadius: AppDimensions.radiusLg,
            ),
          )),
          const SizedBox(height: AppDimensions.spacingLg),
          const ShimmerButton(height: 50),
        ],
      ),
    );
  }
}
`);

// 4. MoreShimmer
const parentMoreDir = path.join(root, 'lib', 'parent', 'more', 'widgets');
ensureDir(parentMoreDir);
fs.writeFileSync(path.join(parentMoreDir, 'more_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class MoreShimmer extends StatelessWidget {
  const MoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(
            height: 100,
            borderRadius: AppDimensions.radiusXl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          const ShimmerSection(titleWidth: 100, subtitleWidth: 150),
          const SizedBox(height: AppDimensions.spacingMd),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: List.generate(8, (index) => const ShimmerCard(
              borderRadius: AppDimensions.radiusLg,
            )),
          ),
        ],
      ),
    );
  }
}
`);

// 5. ParentSettingsShimmer
const parentSettingsDir = path.join(root, 'lib', 'parent', 'settings', 'widgets');
ensureDir(parentSettingsDir);
fs.writeFileSync(path.join(parentSettingsDir, 'parent_settings_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class ParentSettingsShimmer extends StatelessWidget {
  const ParentSettingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(
            height: 110,
            borderRadius: AppDimensions.radiusXl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          ...List.generate(5, (index) => const Padding(
            padding: EdgeInsets.only(bottom: AppDimensions.spacingSm),
            child: ShimmerListTile(
              leadingSize: 40,
              titleWidth: 130,
              subtitleWidth: 180,
              trailingWidth: 40,
            ),
          )),
        ],
      ),
    );
  }
}
`);

// ==========================================
// TEACHER MODULE MISSING SHIMMERS
// ==========================================

// 6. TeacherMarksShimmer
const teacherMarksDir = path.join(root, 'lib', 'teacher', 'marks', 'widgets');
ensureDir(teacherMarksDir);
fs.writeFileSync(path.join(teacherMarksDir, 'teacher_marks_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class TeacherMarksShimmer extends StatelessWidget {
  const TeacherMarksShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 80, borderRadius: AppDimensions.radiusXl),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: const [
              Expanded(child: ShimmerBox(height: 48, borderRadius: AppDimensions.borderRadiusMd)),
              SizedBox(width: AppDimensions.spacingMd),
              Expanded(child: ShimmerBox(height: 48, borderRadius: AppDimensions.borderRadiusMd)),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(6, (index) => const ShimmerListTile(
            leadingSize: 38,
            titleWidth: 120,
            subtitleWidth: 80,
            trailingWidth: 50,
          )),
        ],
      ),
    );
  }
}
`);

// 7. TeacherMoreShimmer
const teacherMoreDir = path.join(root, 'lib', 'teacher', 'more', 'widgets');
ensureDir(teacherMoreDir);
fs.writeFileSync(path.join(teacherMoreDir, 'teacher_more_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class TeacherMoreShimmer extends StatelessWidget {
  const TeacherMoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 100, borderRadius: AppDimensions.radiusXl),
          const SizedBox(height: AppDimensions.spacingXl),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: List.generate(8, (index) => const ShimmerCard(borderRadius: AppDimensions.radiusLg)),
          ),
        ],
      ),
    );
  }
}
`);

// ==========================================
// LEADERSHIP MODULE MISSING SHIMMERS
// ==========================================

// 8. LeadershipOperationsShimmer
const leadOpsDir = path.join(root, 'lib', 'leadership', 'operations', 'widgets');
ensureDir(leadOpsDir);
fs.writeFileSync(path.join(leadOpsDir, 'leadership_operations_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipOperationsShimmer extends StatelessWidget {
  const LeadershipOperationsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 130, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: const [
              Expanded(child: ShimmerStatCard(height: 90)),
              SizedBox(width: AppDimensions.spacingMd),
              Expanded(child: ShimmerStatCard(height: 90)),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ShimmerCard(height: 100, borderRadius: AppDimensions.radiusXl),
          )),
        ],
      ),
    );
  }
}
`);

// 9. LeadershipAlertsShimmer
const leadAlertsDir = path.join(root, 'lib', 'leadership', 'alerts', 'widgets');
ensureDir(leadAlertsDir);
fs.writeFileSync(path.join(leadAlertsDir, 'leadership_alerts_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipAlertsShimmer extends StatelessWidget {
  const LeadershipAlertsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 120, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(5, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ShimmerCard(height: 110, borderRadius: AppDimensions.radiusXl),
          )),
        ],
      ),
    );
  }
}
`);

// 10. LeadershipAnnouncementsShimmer
const leadAnnounceDir = path.join(root, 'lib', 'leadership', 'announcements', 'widgets');
ensureDir(leadAnnounceDir);
fs.writeFileSync(path.join(leadAnnounceDir, 'leadership_announcements_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipAnnouncementsShimmer extends StatelessWidget {
  const LeadershipAnnouncementsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 130, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ShimmerCard(height: 120, borderRadius: AppDimensions.radiusXl),
          )),
        ],
      ),
    );
  }
}
`);

// 11. LeadershipAttendanceShimmer
const leadAttDir = path.join(root, 'lib', 'leadership', 'attendance', 'widgets');
ensureDir(leadAttDir);
fs.writeFileSync(path.join(leadAttDir, 'leadership_attendance_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipAttendanceShimmer extends StatelessWidget {
  const LeadershipAttendanceShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 130, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: const [
              Expanded(child: ShimmerStatCard(height: 90)),
              SizedBox(width: AppDimensions.spacingMd),
              Expanded(child: ShimmerStatCard(height: 90)),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          const ShimmerCard(height: 200, borderRadius: AppDimensions.radiusXl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(3, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
            child: ShimmerCard(height: 80, borderRadius: AppDimensions.radiusLg),
          )),
        ],
      ),
    );
  }
}
`);

// 12. LeadershipTransportShimmer
const leadTransDir = path.join(root, 'lib', 'leadership', 'transport', 'widgets');
ensureDir(leadTransDir);
fs.writeFileSync(path.join(leadTransDir, 'leadership_transport_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipTransportShimmer extends StatelessWidget {
  const LeadershipTransportShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 120, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: const [
              Expanded(child: ShimmerStatCard(height: 90)),
              SizedBox(width: AppDimensions.spacingMd),
              Expanded(child: ShimmerStatCard(height: 90)),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ShimmerCard(height: 90, borderRadius: AppDimensions.radiusXl),
          )),
        ],
      ),
    );
  }
}
`);

// 13. LeadershipBranchesShimmer
const leadBranchesDir = path.join(root, 'lib', 'leadership', 'branches', 'widgets');
ensureDir(leadBranchesDir);
fs.writeFileSync(path.join(leadBranchesDir, 'leadership_branches_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipBranchesShimmer extends StatelessWidget {
  const LeadershipBranchesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 120, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ShimmerCard(height: 140, borderRadius: AppDimensions.radiusXl),
          )),
        ],
      ),
    );
  }
}
`);

// 14. LeadershipCalendarShimmer
const leadCalDir = path.join(root, 'lib', 'leadership', 'calendar', 'widgets');
ensureDir(leadCalDir);
fs.writeFileSync(path.join(leadCalDir, 'leadership_calendar_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipCalendarShimmer extends StatelessWidget {
  const LeadershipCalendarShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 140, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(5, (index) => const ShimmerListTile(
            leadingSize: 44,
            titleWidth: 140,
            subtitleWidth: 100,
            trailingWidth: 40,
          )),
        ],
      ),
    );
  }
}
`);

// 15. LeadershipReportsShimmer
const leadRepDir = path.join(root, 'lib', 'leadership', 'reports', 'widgets');
ensureDir(leadRepDir);
fs.writeFileSync(path.join(leadRepDir, 'leadership_reports_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipReportsShimmer extends StatelessWidget {
  const LeadershipReportsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 120, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(6, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ShimmerCard(height: 85, borderRadius: AppDimensions.radiusLg),
          )),
        ],
      ),
    );
  }
}
`);

// 16. LeadershipSettingsShimmer
const leadSetDir = path.join(root, 'lib', 'leadership', 'settings', 'widgets');
ensureDir(leadSetDir);
fs.writeFileSync(path.join(leadSetDir, 'leadership_settings_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipSettingsShimmer extends StatelessWidget {
  const LeadershipSettingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 110, borderRadius: AppDimensions.radiusXl),
          const SizedBox(height: AppDimensions.spacingXl),
          ...List.generate(5, (index) => const ShimmerListTile(
            leadingSize: 40,
            titleWidth: 140,
            subtitleWidth: 180,
            trailingWidth: 40,
          )),
        ],
      ),
    );
  }
}
`);

console.log('All missing screen shimmers created successfully!');
