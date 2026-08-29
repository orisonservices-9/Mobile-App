import 'package:orison_parent_app/parent/attendance/widgets/attendance_shimmer.dart';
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

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

enum _DayStatus { present, absent, late, holiday, future }

class _AttendancePageState extends State<AttendancePage> {
  late DateTime month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    month = DateTime(now.year, now.month);
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return month.year == now.year && month.month == now.month;
  }

  void _moveMonth(int change) {
    final target = DateTime(month.year, month.month + change);
    final now = DateTime.now();
    if (target.isAfter(DateTime(now.year, now.month))) return;
    setState(() => month = target);
  }

  bool _isHoliday(DateTime date) {
    if (date.weekday == DateTime.sunday) return true;
    final weekOfMonth = ((date.day - 1) ~/ 7) + 1;
    return date.weekday == DateTime.saturday &&
        (weekOfMonth == 2 || weekOfMonth == 4);
  }

  _DayStatus _statusFor(DateTime date) {
    final today = DateUtils.dateOnly(DateTime.now());
    if (DateUtils.dateOnly(date).isAfter(today)) return _DayStatus.future;
    if (_isHoliday(date)) return _DayStatus.holiday;
    if ((date.day + date.month * 2) % 17 == 0) return _DayStatus.absent;
    if ((date.day + date.month) % 13 == 0) return _DayStatus.late;
    return _DayStatus.present;
  }

  ({int working, int holidays, int present, int absent, int late})
      _monthStats() {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    var working = 0, holidays = 0, present = 0, absent = 0, late = 0;
    for (var day = 1; day <= days; day++) {
      final date = DateTime(month.year, month.month, day);
      if (_isHoliday(date)) {
        holidays++;
      } else {
        working++;
      }
      switch (_statusFor(date)) {
        case _DayStatus.present:
          present++;
        case _DayStatus.absent:
          absent++;
        case _DayStatus.late:
          present++;
          late++;
        case _DayStatus.holiday:
        case _DayStatus.future:
          break;
      }
    }
    return (
      working: working,
      holidays: holidays,
      present: present,
      absent: absent,
      late: late,
    );
  }

  Future<void> _chooseMonth() async {
    final now = DateTime.now();
    final months =
        List.generate(12, (index) => DateTime(now.year, now.month - index));
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select month',
                  style: TextStyleHelper.instance.title20ExtraBoldPlusJakartaSans),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: months.length,
                  itemBuilder: (context, index) {
                    final value = months[index];
                    final selected =
                        value.year == month.year && value.month == month.month;
                    return ListTile(
                      leading: Icon(Icons.calendar_month_outlined,
                          color: selected ? orisonRed : Colors.black45),
                      title: Text(DateFormat('MMMM yyyy').format(value),
                          style: TextStyle(
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w500)),
                      trailing: selected
                          ? const Icon(Icons.check_circle, color: orisonRed)
                          : null,
                      onTap: () {
                        setState(() => month = value);
                        Navigator.pop(sheetContext);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Attendance')),
        body: const AttendanceShimmer(),
      );
    }
    final state = parentState;
    final stats = _monthStats();
    return Scaffold(
      appBar: AppBar(title: Text('Attendance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF12382D), Color(0xFF087856)],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x24255F4B),
                    blurRadius: 20,
                    offset: Offset(0, 10)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(state.student.name.characters.first,
                      style: TextStyleHelper.instance.title21BlackPlusJakartaSans.copyWith(color: Colors.white)),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.student.name,
                          style: TextStyleHelper.instance.title18ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
                      Text(state.student.className,
                          style: const TextStyle(color: Colors.white60)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('ATTENDANCE',
                        style: TextStyleHelper.instance.body8BoldPlusJakartaSans.copyWith(color: Colors.white54, letterSpacing: 1.1)),
                    Text(
                      stats.present + stats.absent == 0
                          ? '—'
                          : '${(stats.present / (stats.present + stats.absent) * 100).toStringAsFixed(1)}%',
                      style: TextStyleHelper.instance.title23BlackPlusJakartaSans.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _AttendanceCalendar(
            month: month,
            isCurrentMonth: _isCurrentMonth,
            statusFor: _statusFor,
            onPrevious: () => _moveMonth(-1),
            onNext: () => _moveMonth(1),
            onChooseMonth: _chooseMonth,
          ),
          const SizedBox(height: 20),
          Text('Monthly summary',
              style: TextStyleHelper.instance.title18ExtraBoldPlusJakartaSans),
          const SizedBox(height: 11),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.75,
            children: [
              _AttendanceStatCard(
                title: 'Working days',
                value: '${stats.working}',
                subtitle: 'Scheduled this month',
                icon: Icons.calendar_today_rounded,
                color: const Color(0xFF2563EB),
              ),
              _AttendanceStatCard(
                title: 'Holidays',
                value: '${stats.holidays}',
                subtitle: 'Sundays & school holidays',
                icon: Icons.celebration_outlined,
                color: const Color(0xFF7C3AED),
              ),
              _AttendanceStatCard(
                title: 'Present days',
                value: '${stats.present}',
                subtitle: '${stats.late} late arrivals included',
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF059669),
              ),
              _AttendanceStatCard(
                title: 'Absent days',
                value: '${stats.absent}',
                subtitle: 'Attendance exceptions',
                icon: Icons.cancel_outlined,
                color: const Color(0xFFDC2626),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceCalendar extends StatelessWidget {
  const _AttendanceCalendar({
    required this.month,
    required this.isCurrentMonth,
    required this.statusFor,
    required this.onPrevious,
    required this.onNext,
    required this.onChooseMonth,
  });

  final DateTime month;
  final bool isCurrentMonth;
  final _DayStatus Function(DateTime) statusFor;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onChooseMonth;

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final leading = DateTime(month.year, month.month).weekday - 1;
    final cellCount = ((leading + days + 6) ~/ 7) * 7;
    const weekDays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton.filledTonal(
                    onPressed: onPrevious,
                    icon: const Icon(Icons.chevron_left_rounded)),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onChooseMonth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(DateFormat('MMMM yyyy').format(month),
                              style: TextStyleHelper.instance.title17ExtraBoldPlusJakartaSans),
                          const SizedBox(width: 5),
                          const Icon(Icons.expand_more_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: isCurrentMonth ? null : onNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Row(
              children: weekDays
                  .map((day) => Expanded(
                        child: Text(day,
                            textAlign: TextAlign.center,
                            style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Colors.black38, letterSpacing: .5)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cellCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 5,
                mainAxisSpacing: 7,
              ),
              itemBuilder: (context, index) {
                final day = index - leading + 1;
                if (day < 1 || day > days) return const SizedBox.shrink();
                final date = DateTime(month.year, month.month, day);
                return _AttendanceDay(date: date, status: statusFor(date));
              },
            ),
            const SizedBox(height: 13),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 13,
              runSpacing: 7,
              children: [
                _CalendarLegend('Present', Color(0xFF059669)),
                _CalendarLegend('Absent', Color(0xFFDC2626)),
                _CalendarLegend('Late', Color(0xFFF59E0B)),
                _CalendarLegend('Holiday', Color(0xFF7C3AED)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceDay extends StatelessWidget {
  const _AttendanceDay({required this.date, required this.status});
  final DateTime date;
  final _DayStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      _DayStatus.present => (const Color(0xFF059669), Icons.check_rounded),
      _DayStatus.absent => (const Color(0xFFDC2626), Icons.close_rounded),
      _DayStatus.late => (const Color(0xFFF59E0B), Icons.schedule_rounded),
      _DayStatus.holiday => (const Color(0xFF7C3AED), Icons.circle),
      _DayStatus.future => (const Color(0xFF94A3B8), Icons.circle_outlined),
    };
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: status == _DayStatus.future ? .04 : .1),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isToday ? ink : color.withValues(alpha: .18),
          width: isToday ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${date.day}',
              style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans.copyWith(color: status == _DayStatus.future ? Colors.black38 : ink)),
          const SizedBox(height: 2),
          Icon(icon,
              size: status == _DayStatus.holiday ? 5 : 11,
              color: status == _DayStatus.future ? Colors.black26 : color),
        ],
      ),
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.black54)),
        ],
      );
}

class _AttendanceStatCard extends StatelessWidget {
  const _AttendanceStatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: .18)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(value,
                          style: TextStyleHelper.instance.title22BlackPlusJakartaSans.copyWith(color: color)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
                      ),
                    ],
                  ),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Colors.black45)),
                ],
              ),
            ),
          ],
        ),
      );
}

