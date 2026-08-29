import 'package:orison_parent_app/teacher/leave/widgets/teacher_leave_shimmer.dart';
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


class TeacherLeavePage extends StatefulWidget {
  const TeacherLeavePage({super.key});

  @override
  State<TeacherLeavePage> createState() => _TeacherLeavePageState();
}

class _TeacherLeavePageState extends State<TeacherLeavePage> {
  String type = 'Casual leave';
  DateTime from =
      DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
  DateTime to = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
  final reason = TextEditingController();
  String? attachment;

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> _selectRange() async {
    final value = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: from, end: to),
    );
    if (value != null) {
      setState(() {
        from = value.start;
        to = value.end;
      });
    }
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null) {
      setState(() => attachment = result.files.single.name);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Staff leave')),
        body: BlocBuilder<TeacherBloc, TeacherState>(
          builder: (context, state) {
            if (state is! TeacherReady) {
              return Center(child: CircularProgressIndicator());
            }
            final requests = state.data.leaveRequests;
            final pending =
                requests.where((item) => item.status == 'Pending').length;
            final approved =
                requests.where((item) => item.status == 'Approved').length;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                const _WorkflowHero(
                  eyebrow: 'STAFF SELF-SERVICE',
                  title: '8 leave days available',
                  subtitle:
                      'Apply with dates, reason and supporting documents. Administration will review it.',
                  icon: Icons.beach_access_rounded,
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                      child: _InsightMetric(
                          label: 'Available', value: '8 days', color: _green)),
                  const SizedBox(width: 9),
                  Expanded(
                      child: _InsightMetric(
                          label: 'Pending',
                          value: '$pending',
                          color: const Color(0xFFE89718))),
                  const SizedBox(width: 9),
                  Expanded(
                      child: _InsightMetric(
                          label: 'Approved', value: '$approved', color: _blue)),
                ]),
                const SizedBox(height: 20),
                const _FormLabel('New leave request'),
                const SizedBox(height: 9),
                DropdownButtonFormField<String>(
                value: type,
                  decoration: const InputDecoration(
                      labelText: 'Leave type',
                      prefixIcon: Icon(Icons.category_outlined)),
                  items: const [
                    'Casual leave',
                    'Medical leave',
                    'Earned leave',
                    'Emergency leave'
                  ]
                      .map((item) =>
                          DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) => setState(() => type = value ?? type),
                ),
                const SizedBox(height: 12),
                _DateSelector(
                  label: '${to.difference(from).inDays + 1} leave day(s)',
                  date: from,
                  endDate: to,
                  onTap: _selectRange,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reason,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Reason for leave',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickAttachment,
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50)),
                  icon: const Icon(Icons.attach_file_rounded),
                  label: Text(attachment ?? 'Attach supporting document'),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    if (reason.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Please enter a reason for leave.')));
                      return;
                    }
                    final request = TeacherLeaveRequest(
                      id: 'TL-${DateTime.now().millisecondsSinceEpoch}',
                      type: type,
                      from: from,
                      to: to,
                      reason: reason.text.trim(),
                      status: 'Pending',
                      attachmentName: attachment,
                    );
                    context
                        .read<TeacherBloc>()
                        .add(TeacherLeaveSubmitted(request));
                    reason.clear();
                    setState(() => attachment = null);
                  },
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52)),
                  icon: const Icon(Icons.send_rounded),
                  label: Text('Submit leave request'),
                ),
                const SizedBox(height: 24),
                const _FormLabel('Request history'),
                const SizedBox(height: 9),
                ...requests
                    .map((request) => _LeaveHistoryCard(request: request)),
              ],
            );
          },
        ),
      );
}

class _LeaveHistoryCard extends StatelessWidget {
  const _LeaveHistoryCard({required this.request});
  final TeacherLeaveRequest request;

  @override
  Widget build(BuildContext context) {
    final color = request.status == 'Approved'
        ? _green
        : request.status == 'Rejected'
            ? SchoolBrand.primary
            : const Color(0xFFE89718);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E5EC)),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13)),
          child: Icon(Icons.event_available_rounded, color: color),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(request.type,
                  style: TextStyleHelper.instance.body12_5BlackPlusJakartaSans),
              const SizedBox(height: 3),
              Text(
                '${_dateFormat.format(request.from)} – ${_dateFormat.format(request.to)} · ${request.days} day(s)',
                style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted),
              ),
              if (request.attachmentName != null)
                Text('Attachment: ${request.attachmentName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: _blue)),
            ],
          ),
        ),
        _StatusTag(text: request.status, color: color),
      ]),
    );
  }
}

