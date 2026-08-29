import 'package:orison_parent_app/teacher/lesson_plans/widgets/teacher_lesson_plans_shimmer.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/brand_config.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/shared/widgets/app_header.dart';
import 'package:orison_parent_app/shared/widgets/app_navbar.dart';
import 'package:orison_parent_app/teacher/core/bloc/teacher_bloc.dart';
import 'package:orison_parent_app/teacher/core/models/teacher_models.dart';
import 'package:orison_parent_app/teacher/teacher_all_pages.dart';

const _navy = AppColors.navy;
const _blue = AppColors.teacherAccent;
const _muted = AppColors.textMuted;
const _green = AppColors.success;
const _royal = AppColors.royal;
const _amber = AppColors.warning;
const _red = AppColors.primary;
const _border = AppColors.border;
final _dateFormat = DateFormat('dd MMM yyyy');

void _open(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: .3)),
        ),
        child: Text(
          text,
          style: TextStyleHelper.instance.body10ExtraBoldInter.copyWith(color: color),
        ),
      );
}

// _PeriodCard from teacher_home_shell.dart lines 514 to 591
class _PeriodCard extends StatelessWidget {
  const _PeriodCard({required this.period});
  final TeacherPeriod period;

  @override
  Widget build(BuildContext context) {
    final active = period.status == 'Next class';
    final done = period.status == 'Completed';
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEEF4FF) : Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: active ? const Color(0xFFBCD0F5) : const Color(0xFFE7EAF0),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('P${period.period}',
                    style: TextStyleHelper.instance.body11BlackPlusJakartaSans.copyWith(color: active ? _blue : _muted)),
                Text(
                    period.startTime
                        .replaceAll(' AM', '')
                        .replaceAll(' PM', ''),
                    style: TextStyleHelper.instance.body10SemiBoldPlusJakartaSans.copyWith(color: _muted)),
              ],
            ),
          ),
          Container(
              width: 3,
              height: 38,
              color: active ? _blue : const Color(0xFFDCE1E9)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${period.classLabel} · ${period.subject}',
                    style: TextStyleHelper.instance.body12_5ExtraBoldPlusJakartaSans),
                const SizedBox(height: 3),
                Text('${period.room}  •  ${period.endTime}',
                    style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: _muted)),
              ],
            ),
          ),
          Icon(
            done
                ? Icons.check_circle_rounded
                : active
                    ? Icons.play_circle_fill_rounded
                    : Icons.schedule_rounded,
            color: done
                ? const Color(0xFF00A878)
                : active
                    ? _blue
                    : const Color(0xFF9AA4B4),
            size: 22,
          ),
        ],
      ),
    );
  }
}


// _PageIntro from teacher_home_shell.dart lines 1840 to 1899
class _PageIntro extends StatelessWidget {
  const _PageIntro(
      {required this.eyebrow,
      required this.title,
      required this.subtitle,
      required this.icon});
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_navy, Color(0xFF244F9C)]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x2510203F), blurRadius: 20, offset: Offset(0, 9))
          ],
        ),
        child: Row(children: [
          Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: Colors.white, size: 28)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(eyebrow,
                    style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Color(0xFFB8C9E6), letterSpacing: .9)),
                const SizedBox(height: 4),
                Text(title,
                    style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFFD1DBEC), height: 1.35)),
              ])),
        ]),
      );
}


// _StatusPill from teacher_home_shell.dart lines 1900 to 1915
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: color)),
      );
}


// _WorkflowHero from package:orison_parent_app/teacher/teacher_all_pages.dart lines 975 to 1040
class _WorkflowHero extends StatelessWidget {
  const _WorkflowHero({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_navy, Color(0xFF244F9C)]),
          borderRadius: BorderRadius.circular(23),
          boxShadow: const [
            BoxShadow(
                color: Color(0x2510203F), blurRadius: 20, offset: Offset(0, 9))
          ],
        ),
        child: Row(children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 27),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(eyebrow,
                    style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: Color(0xFFB8C9E6), letterSpacing: .8)),
                const SizedBox(height: 4),
                Text(title,
                    style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFFD1DBEC), height: 1.35)),
              ],
            ),
          ),
        ]),
      );
}


// _DateSelector from package:orison_parent_app/teacher/teacher_all_pages.dart lines 1041 to 1071
class _DateSelector extends StatelessWidget {
  const _DateSelector({
    required this.label,
    required this.date,
    required this.onTap,
    this.endDate,
  });
  final String label;
  final DateTime date;
  final DateTime? endDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Color(0xFFE1E5EC))),
        leading: const Icon(Icons.event_rounded, color: _blue),
        title: Text(label, style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: _muted)),
        subtitle: Text(
          endDate == null
              ? _dateFormat.format(date)
              : '${_dateFormat.format(date)} – ${_dateFormat.format(endDate!)}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        trailing: const Icon(Icons.edit_calendar_rounded),
        onTap: onTap,
      );
}


// _InsightMetric from package:orison_parent_app/teacher/teacher_all_pages.dart lines 1072 to 1099
class _InsightMetric extends StatelessWidget {
  const _InsightMetric(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: .14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
          ],
        ),
      );
}


// _StatusTag from package:orison_parent_app/teacher/teacher_all_pages.dart lines 1100 to 1116
class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: color)),
      );
}


// _FormLabel from package:orison_parent_app/teacher/teacher_all_pages.dart lines 1117 to 1124
class _FormLabel extends StatelessWidget {
  const _FormLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: TextStyleHelper.instance.body13BlackPlusJakartaSans);
}


// _EmptyState from package:orison_parent_app/teacher/teacher_all_pages.dart lines 1125 to 1152
class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE1E5EC))),
        child: Column(children: [
          Icon(icon, color: _blue, size: 38),
          const SizedBox(height: 10),
          Text(title,
              style:
                  TextStyleHelper.instance.body14BlackPlusJakartaSans),
          const SizedBox(height: 4),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: _muted)),
        ]),
      );
}


class TeacherLessonPlansPage extends StatelessWidget {
  const TeacherLessonPlansPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Lesson plans')),
        body: BlocBuilder<TeacherBloc, TeacherState>(
          builder: (context, state) {
            if (state is! TeacherReady) {
              return Center(child: CircularProgressIndicator());
            }
            final plans = state.data.lessonPlans;
            final active = plans
                .where((plan) =>
                    plan.status == 'Today' || plan.status == 'In progress')
                .toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _WorkflowHero(
                  eyebrow: 'ADMIN-ASSIGNED CURRICULUM',
                  title: 'Today’s teaching plan',
                  subtitle:
                      '${active.length} active plans · ${plans.where((plan) => plan.status == 'Completed').length} completed',
                  icon: Icons.menu_book_rounded,
                ),
                const SizedBox(height: 18),
                if (active.isEmpty)
                  const _EmptyState(
                    icon: Icons.task_alt_rounded,
                    title: 'Today’s plans are complete',
                    message: 'Upcoming plans remain visible below.',
                  )
                else ...[
                  const _FormLabel('Assigned for today'),
                  const SizedBox(height: 9),
                  ...active.map((plan) => _LessonPlanCard(plan: plan)),
                ],
                const SizedBox(height: 14),
                const _FormLabel('Timeline and upcoming plans'),
                const SizedBox(height: 9),
                ...plans
                    .where((plan) => !active.contains(plan))
                    .map((plan) => _LessonPlanCard(plan: plan)),
              ],
            );
          },
        ),
      );
}

class _LessonPlanCard extends StatelessWidget {
  const _LessonPlanCard({required this.plan});
  final TeacherLessonPlan plan;

  @override
  Widget build(BuildContext context) {
    final complete = plan.status == 'Completed';
    final color = complete
        ? _green
        : plan.status == 'Upcoming'
            ? _blue
            : const Color(0xFFE89718);
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE1E5EC)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _StatusTag(text: plan.status, color: color),
          const Spacer(),
          Text(plan.periodLabel,
              style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
        ]),
        const SizedBox(height: 11),
        Text(plan.lesson,
            style: TextStyleHelper.instance.body14BlackPlusJakartaSans),
        const SizedBox(height: 4),
        Text('${plan.classLabel} · ${plan.subject}',
            style: TextStyleHelper.instance.body10_5BoldPlusJakartaSans.copyWith(color: _blue)),
        const SizedBox(height: 9),
        Text(plan.objective,
            style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: _muted, height: 1.4)),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.timeline_rounded, size: 17, color: _muted),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              '${_dateFormat.format(plan.startDate)} – ${_dateFormat.format(plan.endDate)}',
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: _muted),
            ),
          ),
          if (!complete && plan.status != 'Upcoming')
            FilledButton.icon(
              onPressed: () => context
                  .read<TeacherBloc>()
                  .add(TeacherLessonPlanCompleted(plan.id)),
              icon: const Icon(Icons.done_rounded, size: 17),
              label: Text('Mark complete'),
            ),
        ]),
      ]),
    );
  }
}

