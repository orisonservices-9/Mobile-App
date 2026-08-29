import 'package:orison_parent_app/teacher/more/widgets/teacher_more_shimmer.dart';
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


class TeacherMorePage extends StatelessWidget {
  const TeacherMorePage({this.data, super.key});
  final TeacherSnapshot? data;

  @override
  Widget build(BuildContext context) {
    TeacherSnapshot? effectiveData = data;
    if (effectiveData == null) {
      final state = context.watch<TeacherBloc>().state;
      if (state is! TeacherReady) {
        return const TeacherMoreShimmer();
      }
      effectiveData = state.data;
    }
    final resolvedData = effectiveData;
    final items = [
      _TeacherService(
          Icons.assignment_add,
          'Homework',
          'Class, subject and attachments',
          const Color(0xFF7A4CE0),
          TeacherHomeworkWorkspacePage(data: resolvedData)),
      _TeacherService(
          Icons.insights_rounded,
          'Student insights',
          'Progress and support signals',
          _blue,
          AdvancedStudentInsightsPage(data: resolvedData)),
      _TeacherService(
          Icons.calendar_month_rounded,
          'My timetable',
          'Periods, rooms and timings',
          const Color(0xFFDF3E80),
          DynamicTeacherTimetablePage(data: resolvedData)),
      _TeacherService(
          Icons.campaign_rounded,
          'Staff notices',
          'Circulars and announcements',
          SchoolBrand.primary,
          TeacherNoticesPage(notices: resolvedData.notices)),
      const _TeacherService(
          Icons.menu_book_rounded,
          'Lesson plans',
          'Today, timeline and completion',
          Color(0xFF008B95),
          TeacherLessonPlansPage()),
      const _TeacherService(Icons.beach_access_rounded, 'Staff leave',
          'Apply and track approvals', Color(0xFF607D3B), TeacherLeavePage()),
      const _TeacherService(
          Icons.chat_bubble_outline_rounded,
          'Parent communication',
          'Secure student conversations',
          Color(0xFF7A4CE0),
          _TeacherInfoPage(
              title: 'Parent communication',
              icon: Icons.chat_bubble_outline_rounded,
              headline: 'School-approved communication',
              description:
                  'Send class updates and respond to parent requests with a complete audit trail.')),
      const _TeacherService(
          Icons.support_agent_rounded,
          'Help desk',
          'School and app support',
          Color(0xFF526177),
          _TeacherInfoPage(
              title: 'Help desk',
              icon: Icons.support_agent_rounded,
              headline: 'How can we help?',
              description:
                  'Raise a school request or report an app issue to the Orison support team.')),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        const _PageIntro(
          eyebrow: 'TEACHER SERVICES',
          title: 'Everything you need',
          subtitle: 'Academic, administrative and support tools.',
          icon: Icons.grid_view_rounded,
        ),
        const SizedBox(height: 18),
        GridView.builder(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.05,
            crossAxisSpacing: 11,
            mainAxisSpacing: 11,
          ),
          itemBuilder: (context, index) => _ServiceTile(item: items[index]),
        ),
        const SizedBox(height: 16),
        ListTile(
          tileColor: _navy,
          textColor: Colors.white,
          iconColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          leading: const Icon(Icons.settings_rounded),
          title: Text('App & account settings',
              style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('Profile, security and notifications',
              style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFFBCC8DE))),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () =>
              _open(context, TeacherSettingsPage(profile: resolvedData.profile)),
        ),
      ],
    );
  }
}

class _TeacherService {
  const _TeacherService(
      this.icon, this.title, this.subtitle, this.color, this.page);
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget page;
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.item});
  final _TeacherService item;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => _open(context, item.page),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E9F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: item.color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(item.icon, color: item.color),
              ),
              const Spacer(),
              Text(item.title,
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
              const SizedBox(height: 3),
              Text(item.subtitle,
                  style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
            ],
          ),
        ),
      );
}

class _SettingTile extends StatelessWidget {
  const _SettingTile(
      {required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 9),
        child: ListTile(
          leading: Icon(icon, color: _blue),
          title: Text(title,
              style:
                  TextStyleHelper.instance.body12_5ExtraBoldPlusJakartaSans),
          subtitle: Text(subtitle,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: _muted)),
          trailing: const Icon(Icons.chevron_right_rounded),
        ),
      );
}

class _TeacherInfoPage extends StatelessWidget {
  const _TeacherInfoPage(
      {required this.title,
      required this.icon,
      required this.headline,
      required this.description});
  final String title;
  final IconData icon;
  final String headline;
  final String description;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _PageIntro(
              eyebrow: 'TEACHER WORKSPACE',
              title: headline,
              subtitle: description,
              icon: icon),
        ),
      );
}
