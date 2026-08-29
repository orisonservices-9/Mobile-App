import 'package:orison_parent_app/parent/exam_comparison/widgets/exam_comparison_shimmer.dart';
import 'dart:async';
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
import 'package:orison_parent_app/core/utils/brand_config.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/parent/parent_all_pages.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/shared/widgets/app_header.dart';
import 'package:orison_parent_app/shared/widgets/app_navbar.dart';
import 'package:orison_parent_app/shared/widgets/parent_module_page.dart';

const _orisonRed = AppColors.primary;
const orisonRed = AppColors.primary;
const _ink = AppColors.textPrimary;
const ink = AppColors.textPrimary;
const _canvas = AppColors.background;
const canvas = AppColors.background;
const _muted = AppColors.textMuted;

final _money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final money = _money;
final _shortDate = DateFormat('dd MMM yyyy');
final shortDate = _shortDate;

class _ParentModulePage extends StatelessWidget {
  const _ParentModulePage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: child,
      );
}


final upcomingParentExams = [
  _ParentExam(
    name: 'Unit Test III',
    dateLabel: '18 – 23 Sep 2026',
    startDate: DateTime(2026, 9, 18),
    detail: 'Timetable published',
    subjects: 6,
  ),
  _ParentExam(
    name: 'Quarterly Examination',
    dateLabel: '12 – 20 Oct 2026',
    startDate: DateTime(2026, 10, 12),
    detail: 'Schedule coming soon',
    subjects: 7,
  ),
];

const completedParentExams = [
  _ParentExam(
    name: 'Term I Examination',
    dateLabel: 'Completed 25 Jul 2026',
    detail: 'Report card published',
    subjects: 6,
    scores: {
      'Mathematics': 96,
      'Science': 95,
      'English': 87,
      'Hindi': 85,
      'Social Studies': 91,
      'Computer Science': 97,
    },
  ),
  _ParentExam(
    name: 'Unit Test II',
    dateLabel: 'Completed 20 May 2026',
    detail: 'Report card published',
    subjects: 6,
    scores: {
      'Mathematics': 88,
      'Science': 90,
      'English': 91,
      'Hindi': 82,
      'Social Studies': 86,
      'Computer Science': 94,
    },
  ),
  _ParentExam(
    name: 'Unit Test I',
    dateLabel: 'Completed 10 Apr 2026',
    detail: 'Report card published',
    subjects: 6,
    scores: {
      'Mathematics': 84,
      'Science': 87,
      'English': 88,
      'Hindi': 80,
      'Social Studies': 83,
      'Computer Science': 90,
    },
  ),
];

class ExamComparisonPage extends StatefulWidget {
  const ExamComparisonPage({super.key});

  @override
  State<ExamComparisonPage> createState() => _ExamComparisonPageState();
}

class _ExamComparisonPageState extends State<ExamComparisonPage> {
  int _currentExam = 0;
  int _comparisonExam = 1;

  @override
  Widget build(BuildContext context) {
    final exams = completedParentExams;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(title: Text('Compare exams')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEDE8FF),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD7CCFF)),
            ),
            child: Row(children: [
              Icon(Icons.insights_rounded, color: Color(0xFF6541E8), size: 30),
              SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('See how Marcus is progressing',
                        style: TextStyleHelper.instance.body16ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF342274))),
                    SizedBox(height: 3),
                    Text(
                        'Select any two completed exams for an instant analysis.',
                        style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Color(0xFF6B5A9B), height: 1.35)),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          _ExamComparisonCard(
            exams: exams,
            currentIndex: _currentExam,
            comparisonIndex: _comparisonExam,
            onCurrentChanged: (value) {
              if (value == null || value == _comparisonExam) return;
              setState(() => _currentExam = value);
            },
            onComparisonChanged: (value) {
              if (value == null || value == _currentExam) return;
              setState(() => _comparisonExam = value);
            },
          ),
        ],
      ),
    );
  }
}

class _ParentExam {
  const _ParentExam({
    required this.name,
    required this.dateLabel,
    required this.detail,
    required this.subjects,
    this.startDate,
    this.scores = const {},
  });

  final String name;
  final String dateLabel;
  final String detail;
  final int subjects;
  final DateTime? startDate;
  final Map<String, int> scores;

  double get average => scores.isEmpty
      ? 0
      : scores.values.reduce((value, score) => value + score) / scores.length;
}

class _ExamCenterHero extends StatelessWidget {
  const _ExamCenterHero({
    required this.nextExam,
    required this.latestExam,
    required this.completedCount,
  });

  final _ParentExam nextExam;
  final _ParentExam latestExam;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final days = nextExam.startDate!.difference(DateTime.now()).inDays + 1;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF24164B), Color(0xFF6B32C9), Color(0xFFEB5A45)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4E2A96).withValues(alpha: .25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('EXAM CENTER',
                  style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans.copyWith(color: Colors.white70, letterSpacing: 1.4)),
              SizedBox(height: 2),
              Text('Marcus\'s progress',
                  style: TextStyleHelper.instance.title21ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('$completedCount results',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .15)),
          ),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('NEXT EXAM',
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1.1)),
              const SizedBox(height: 5),
              Text(nextExam.name,
                  style: TextStyleHelper.instance.body16ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
              Text(nextExam.dateLabel,
                  style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Colors.white70)),
            ]),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD166),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(children: [
                Text('${days < 0 ? 0 : days}',
                    style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: Color(0xFF3A214E), height: 1)),
                Text('DAYS',
                    style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Color(0xFF3A214E))),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          const Icon(Icons.auto_graph_rounded,
              color: Color(0xFFFFD166), size: 18),
          const SizedBox(width: 7),
          Text('Latest overall ${latestExam.average.toStringAsFixed(1)}%',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
          const Spacer(),
          Text('A+ grade',
              style: TextStyle(
                  color: Colors.white70, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}

class _ExamSectionTitle extends StatelessWidget {
  const _ExamSectionTitle({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        const SizedBox(width: 11),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style:
                    TextStyleHelper.instance.title18ExtraBoldPlusJakartaSans),
            Text(subtitle,
                style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
          ]),
        ),
      ]);
}

class _UpcomingExamCard extends StatelessWidget {
  const _UpcomingExamCard({required this.exam, required this.isNext});
  final _ParentExam exam;
  final bool isNext;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color:
                  isNext ? const Color(0xFFB6A3FF) : const Color(0xFFE8E7EC)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .035),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 50,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFF0ECFF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.edit_calendar_rounded,
                  color: Color(0xFF6D4AFF), size: 27),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(exam.name,
                            style: TextStyleHelper.instance.body15ExtraBoldPlusJakartaSans),
                      ),
                      if (isNext)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE8FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('NEXT',
                              style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Color(0xFF6541E8))),
                        ),
                    ]),
                    const SizedBox(height: 5),
                    Text(exam.dateLabel,
                        style: const TextStyle(
                            color: Color(0xFF6541E8),
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text('${exam.subjects} subjects  •  ${exam.detail}',
                        style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
                  ]),
            ),
          ]),
          if (isNext) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 11),
            Row(children: [
              Icon(Icons.check_circle_rounded,
                  color: Color(0xFF07966C), size: 17),
              SizedBox(width: 7),
              Expanded(
                child: Text('Timetable is ready to view',
                    style:
                        TextStyleHelper.instance.body12BoldPlusJakartaSans),
              ),
              Text('View schedule',
                  style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF6541E8))),
            ]),
          ],
        ]),
      );
}

class _CompletedExamCard extends StatelessWidget {
  const _CompletedExamCard({required this.exam});
  final _ParentExam exam;

  String get grade => exam.average >= 90
      ? 'A+'
      : exam.average >= 80
          ? 'A'
          : 'B+';

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8E7EC)),
        ),
        child: Row(children: [
          Container(
            width: 58,
            height: 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF07A77A), Color(0xFF087D68)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(exam.average.toStringAsFixed(0),
                  style: TextStyleHelper.instance.title21BlackPlusJakartaSans.copyWith(color: Colors.white)),
              Text('PERCENT',
                  style: TextStyleHelper.instance.body7ExtraBoldPlusJakartaSans.copyWith(color: Colors.white70)),
            ]),
          ),
          const SizedBox(width: 13),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(exam.name,
                  style: TextStyleHelper.instance.body15ExtraBoldPlusJakartaSans),
              const SizedBox(height: 4),
              Text(exam.dateLabel,
                  style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F8F1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('Grade $grade',
                      style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF087D68))),
                ),
                const SizedBox(width: 8),
                Text('${exam.subjects} subjects',
                    style:
                        TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
              ]),
            ]),
          ),
          const Icon(Icons.picture_as_pdf_rounded,
              color: Color(0xFFD94A48), size: 24),
        ]),
      );
}

class _ExamComparisonCard extends StatelessWidget {
  const _ExamComparisonCard({
    required this.exams,
    required this.currentIndex,
    required this.comparisonIndex,
    required this.onCurrentChanged,
    required this.onComparisonChanged,
  });

  final List<_ParentExam> exams;
  final int currentIndex;
  final int comparisonIndex;
  final ValueChanged<int?> onCurrentChanged;
  final ValueChanged<int?> onComparisonChanged;

  @override
  Widget build(BuildContext context) {
    final current = exams[currentIndex];
    final previous = exams[comparisonIndex];
    final changes = current.scores.entries
        .map((entry) => MapEntry(entry.key,
            entry.value - (previous.scores[entry.key] ?? entry.value)))
        .toList();
    final biggestGain = changes.reduce((a, b) => a.value > b.value ? a : b);
    final declined = changes.where((entry) => entry.value < 0).toList();
    final difference = current.average - previous.average;
    final stronger = difference >= 0 ? current : previous;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF171526),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF171526).withValues(alpha: .18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFB59AFF).withValues(alpha: .18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Color(0xFFC9B9FF), size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Smart exam comparison',
                  style: TextStyleHelper.instance.title17ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
              Text('Auto-generated from published marks',
                  style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white54)),
            ]),
          ),
        ]),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
            child: _ExamSelectField(
              label: 'LATEST EXAM',
              value: currentIndex,
              exams: exams,
              blockedIndex: comparisonIndex,
              onChanged: onCurrentChanged,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(8, 20, 8, 0),
            child: Icon(Icons.compare_arrows_rounded, color: Colors.white54),
          ),
          Expanded(
            child: _ExamSelectField(
              label: 'COMPARE WITH',
              value: comparisonIndex,
              exams: exams,
              blockedIndex: currentIndex,
              onChanged: onComparisonChanged,
            ),
          ),
        ]),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: difference >= 0
                  ? [const Color(0xFF0B745D), const Color(0xFF125046)]
                  : [const Color(0xFF9E453D), const Color(0xFF672F37)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(children: [
            Icon(
                difference >= 0
                    ? Icons.trending_up_rounded
                    : Icons.insights_rounded,
                color: Colors.white,
                size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${stronger.name} scored higher',
                        style: TextStyleHelper.instance.body15ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
                    const SizedBox(height: 3),
                    Text(
                      '${current.average.toStringAsFixed(1)}% vs ${previous.average.toStringAsFixed(1)}% overall',
                      style:
                          TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Colors.white70),
                    ),
                  ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                  '${difference >= 0 ? '+' : ''}${difference.toStringAsFixed(1)}%',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: _ExamInsightTile(
              icon: Icons.rocket_launch_rounded,
              iconColor: const Color(0xFF69E6BC),
              label: 'BIGGEST IMPROVEMENT',
              title: biggestGain.value > 0
                  ? '${biggestGain.key}  +${biggestGain.value}'
                  : 'Scores remained steady',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ExamInsightTile(
              icon: Icons.support_rounded,
              iconColor: const Color(0xFFFF8B86),
              label: 'NEEDS SUPPORT',
              title: declined.isEmpty
                  ? 'No subject declined'
                  : '${declined.first.key}  ${declined.first.value}',
            ),
          ),
        ]),
        const SizedBox(height: 19),
        Row(children: [
          Expanded(
            child: Text('Subject performance',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          Text('${current.name.replaceAll(' Examination', '')}  /  Previous',
              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Colors.white38)),
        ]),
        const SizedBox(height: 10),
        ...changes.map((entry) => _ExamScoreRow(
              subject: entry.key,
              currentScore: current.scores[entry.key]!,
              previousScore: previous.scores[entry.key]!,
              change: entry.value,
            )),
        if (declined.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6F68).withValues(alpha: .1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                  color: const Color(0xFFFF7770).withValues(alpha: .2)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.lightbulb_rounded,
                  color: Color(0xFFFFB35C), size: 20),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  '${declined.first.key} decreased by ${declined.first.value.abs()} marks. A focused weekly revision plan can help recover this gap before ${upcomingParentExams.first.name}.',
                  style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Colors.white70, height: 1.4),
                ),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _ExamSelectField extends StatelessWidget {
  const _ExamSelectField({
    required this.label,
    required this.value,
    required this.exams,
    required this.blockedIndex,
    required this.onChanged,
  });
  final String label;
  final int value;
  final List<_ParentExam> exams;
  final int blockedIndex;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Colors.white38, letterSpacing: .7)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Colors.white.withValues(alpha: .08)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: value,
                isExpanded: true,
                dropdownColor: const Color(0xFF27243A),
                iconEnabledColor: Colors.white54,
                style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: Colors.white),
                items: exams.asMap().entries.map((entry) {
                  return DropdownMenuItem<int>(
                    value: entry.key,
                    enabled: entry.key != blockedIndex,
                    child: Text(entry.value.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      );
}

class _ExamInsightTile extends StatelessWidget {
  const _ExamInsightTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.title,
  });
  final IconData icon;
  final Color iconColor;
  final String label;
  final String title;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: .07)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Colors.white38)),
          const SizedBox(height: 3),
          Text(title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
        ]),
      );
}

class _ExamScoreRow extends StatelessWidget {
  const _ExamScoreRow({
    required this.subject,
    required this.currentScore,
    required this.previousScore,
    required this.change,
  });
  final String subject;
  final int currentScore;
  final int previousScore;
  final int change;

  @override
  Widget build(BuildContext context) {
    final color =
        change >= 0 ? const Color(0xFF69E6BC) : const Color(0xFFFF8B86);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Expanded(
          child: Text(subject,
              style: TextStyleHelper.instance.body12SemiBoldPlusJakartaSans.copyWith(color: Colors.white70)),
        ),
        SizedBox(
          width: 62,
          child: Text('$currentScore  /  $previousScore',
              textAlign: TextAlign.right,
              style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
        ),
        const SizedBox(width: 9),
        Container(
          width: 38,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('${change >= 0 ? '+' : ''}$change',
              textAlign: TextAlign.center,
              style: TextStyleHelper.instance.body10BlackPlusJakartaSans.copyWith(color: color)),
        ),
      ]),
    );
  }
}
