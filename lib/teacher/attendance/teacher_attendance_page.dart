import 'package:orison_parent_app/teacher/attendance/widgets/teacher_attendance_shimmer.dart';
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
    final state = context.watch<TeacherBloc>().state;
    if (state is! TeacherReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Attendance')),
        body: const TeacherAttendanceShimmer(),
      );
    }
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


class TeacherAttendancePage extends StatefulWidget {
  const TeacherAttendancePage(
      {required this.data, this.initialClassId, super.key});
  final TeacherSnapshot data;
  final String? initialClassId;

  @override
  State<TeacherAttendancePage> createState() => _TeacherAttendancePageState();
}

class _TeacherAttendancePageState extends State<TeacherAttendancePage> {
  late String classId;
  late Map<String, String> statuses;
  final search = TextEditingController();
  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());
  String query = '';

  @override
  void initState() {
    super.initState();
    final assignedClass =
        widget.data.classes.firstWhere((item) => item.canTakeAttendance);
    classId = assignedClass.id;
    statuses = {
      for (final student in widget.data.students) student.id: 'Present'
    };
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void _markAll(String status) => setState(() {
        for (final student in widget.data.students) {
          statuses[student.id] = status;
        }
      });

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final value = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: today.subtract(const Duration(days: 90)),
      lastDate: today,
      helpText: 'Select attendance date',
    );
    if (value != null) setState(() => selectedDate = value);
  }

  String get _dateLabel {
    final today = DateUtils.dateOnly(DateTime.now());
    if (DateUtils.isSameDay(selectedDate, today)) return 'Today';
    return '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final present = statuses.values.where((value) => value == 'Present').length;
    final absent = statuses.values.where((value) => value == 'Absent').length;
    final assignedClass =
        widget.data.classes.firstWhere((item) => item.id == classId);
    final filteredStudents = widget.data.students.where((student) {
      final normalized = query.trim().toLowerCase();
      return normalized.isEmpty ||
          student.name.toLowerCase().contains(normalized) ||
          student.roll.toLowerCase().contains(normalized);
    }).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Mark attendance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _PageIntro(
              eyebrow: 'LIVE CLASS REGISTER',
              title: assignedClass.label,
              subtitle:
                  '${assignedClass.subject} · First-period attendance responsibility',
              icon: Icons.how_to_reg_rounded),
          const SizedBox(height: 15),
          InkWell(
            onTap: _selectDate,
            borderRadius: BorderRadius.circular(17),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFE1E5EC)),
              ),
              child: Row(children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _blue.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.calendar_month_rounded, color: _blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Attendance date',
                          style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: _muted)),
                      const SizedBox(height: 2),
                      Text(
                        '$_dateLabel · ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        style: TextStyleHelper.instance.body13BlackPlusJakartaSans,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_calendar_rounded, color: _blue),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _AttendanceSummary(
                      label: 'Present',
                      value: present,
                      color: const Color(0xFF00A878))),
              const SizedBox(width: 8),
              Expanded(
                  child: _AttendanceSummary(
                      label: 'Absent',
                      value: absent,
                      color: SchoolBrand.primary)),
            ],
          ),
          const SizedBox(height: 16),
          Text('Bulk update',
              style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
          const SizedBox(height: 9),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _markAll('Present'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF00A878),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.done_all_rounded, size: 19),
                label: Text('All present'),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _markAll('Absent'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SchoolBrand.primary,
                  side: const BorderSide(color: SchoolBrand.primary),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.person_off_rounded, size: 19),
                label: Text('All absent'),
              ),
            ),
          ]),
          const SizedBox(height: 17),
          TextField(
            controller: search,
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              labelText: 'Search student name or roll number',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        search.clear();
                        setState(() => query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: Text('Student register',
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
            ),
            Text('${filteredStudents.length} students',
                style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: _muted)),
          ]),
          const SizedBox(height: 9),
          if (filteredStudents.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: Text('No students match your search.')),
            ),
          ...filteredStudents.map((student) => _AttendanceStudent(
                student: student,
                value: statuses[student.id]!,
                onChanged: (value) =>
                    setState(() => statuses[student.id] = value),
              )),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: () {
            context.read<TeacherBloc>().add(
                TeacherAttendanceSubmitted(classId, selectedDate, statuses));
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          icon: const Icon(Icons.cloud_done_rounded),
          label: Text('Save ${_dateLabel.toLowerCase()} attendance'),
        ),
      ),
    );
  }
}

class _AttendanceSummary extends StatelessWidget {
  const _AttendanceSummary(
      {required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .09),
            borderRadius: BorderRadius.circular(15)),
        child: Column(children: [
          Text('$value',
              style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: color)),
          Text(label, style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
        ]),
      );
}

class _AttendanceStudent extends StatelessWidget {
  const _AttendanceStudent(
      {required this.student, required this.value, required this.onChanged});
  final TeacherStudent student;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE5E9F0))),
        child: Row(children: [
          CircleAvatar(
              backgroundColor: const Color(0xFFEDF3FF),
              child: Text(student.name.substring(0, 1),
                  style: const TextStyle(
                      color: _blue, fontWeight: FontWeight.w900))),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(student.name,
                    style: TextStyleHelper.instance.body12_5ExtraBoldPlusJakartaSans),
                Text('Roll ${student.roll}',
                    style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: _muted)),
              ])),
          SegmentedButton<String>(
            showSelectedIcon: false,
            style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(
                    TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans)),
            segments: const [
              ButtonSegment(
                  value: 'Present',
                  icon: Icon(Icons.check_rounded, size: 15),
                  label: Text('Present')),
              ButtonSegment(
                  value: 'Absent',
                  icon: Icon(Icons.close_rounded, size: 15),
                  label: Text('Absent')),
            ],
            selected: {value},
            onSelectionChanged: (selected) => onChanged(selected.first),
          ),
        ]),
      );
}

