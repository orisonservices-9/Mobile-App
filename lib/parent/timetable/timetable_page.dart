import 'package:orison_parent_app/parent/timetable/widgets/timetable_shimmer.dart';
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

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  late DateTime _selectedDate;

  static const _weeklyLessons = <int, List<_TimetableLesson>>{
    DateTime.monday: [
      _TimetableLesson(1, '08:30 – 09:15', 'English', 'Ms. Wilson', 'Room 204',
          Icons.menu_book_rounded, Color(0xFF8A43C6)),
      _TimetableLesson(2, '09:15 – 10:00', 'Mathematics', 'Ms. Rao', 'Room 204',
          Icons.calculate_rounded, Color(0xFF3157C8)),
      _TimetableLesson(3, '10:20 – 11:05', 'Science', 'Mr. Sharma',
          'Science Lab', Icons.science_rounded, Color(0xFF07966C)),
      _TimetableLesson(4, '11:05 – 11:50', 'Computer Science', 'Mr. Reddy',
          'Computer Lab', Icons.computer_rounded, Color(0xFF097A9B)),
      _TimetableLesson(5, '12:30 – 01:15', 'Social Studies', 'Ms. Khan',
          'Room 204', Icons.public_rounded, Color(0xFFD57912)),
      _TimetableLesson(6, '01:15 – 02:00', 'Physical Education', 'Mr. Arjun',
          'School Ground', Icons.sports_basketball_rounded, Color(0xFFD14A45)),
    ],
    DateTime.tuesday: [
      _TimetableLesson(1, '08:30 – 09:15', 'Mathematics', 'Ms. Rao', 'Room 204',
          Icons.calculate_rounded, Color(0xFF3157C8)),
      _TimetableLesson(2, '09:15 – 10:00', 'Hindi', 'Mrs. Verma', 'Room 204',
          Icons.translate_rounded, Color(0xFFDB2777)),
      _TimetableLesson(3, '10:20 – 11:05', 'English', 'Ms. Wilson', 'Room 204',
          Icons.menu_book_rounded, Color(0xFF8A43C6)),
      _TimetableLesson(4, '11:05 – 11:50', 'Science Lab', 'Mr. Sharma',
          'Science Lab', Icons.biotech_rounded, Color(0xFF07966C)),
      _TimetableLesson(5, '12:30 – 01:15', 'Computer Science', 'Mr. Reddy',
          'Computer Lab', Icons.computer_rounded, Color(0xFF097A9B)),
      _TimetableLesson(6, '01:15 – 02:00', 'Visual Arts', 'Ms. Meera',
          'Art Studio', Icons.palette_rounded, Color(0xFFE56B38)),
    ],
    DateTime.wednesday: [
      _TimetableLesson(1, '08:30 – 09:15', 'English', 'Ms. Wilson', 'Room 204',
          Icons.menu_book_rounded, Color(0xFF8A43C6)),
      _TimetableLesson(2, '09:15 – 10:00', 'Science', 'Mr. Sharma', 'Room 204',
          Icons.science_rounded, Color(0xFF07966C)),
      _TimetableLesson(3, '10:20 – 11:05', 'Mathematics', 'Ms. Rao', 'Room 204',
          Icons.calculate_rounded, Color(0xFF3157C8)),
      _TimetableLesson(4, '11:05 – 11:50', 'Computer Science', 'Mr. Reddy',
          'Computer Lab', Icons.computer_rounded, Color(0xFF097A9B)),
      _TimetableLesson(5, '12:30 – 01:15', 'Social Studies', 'Ms. Khan',
          'Room 204', Icons.public_rounded, Color(0xFFD57912)),
      _TimetableLesson(6, '01:15 – 02:00', 'Physical Education', 'Mr. Arjun',
          'School Ground', Icons.sports_basketball_rounded, Color(0xFFD14A45)),
    ],
    DateTime.thursday: [
      _TimetableLesson(1, '08:30 – 09:15', 'Hindi', 'Mrs. Verma', 'Room 204',
          Icons.translate_rounded, Color(0xFFDB2777)),
      _TimetableLesson(2, '09:15 – 10:00', 'Mathematics', 'Ms. Rao', 'Room 204',
          Icons.calculate_rounded, Color(0xFF3157C8)),
      _TimetableLesson(3, '10:20 – 11:05', 'Science', 'Mr. Sharma', 'Room 204',
          Icons.science_rounded, Color(0xFF07966C)),
      _TimetableLesson(4, '11:05 – 11:50', 'English', 'Ms. Wilson', 'Room 204',
          Icons.menu_book_rounded, Color(0xFF8A43C6)),
      _TimetableLesson(5, '12:30 – 01:15', 'Computer Lab', 'Mr. Reddy',
          'Computer Lab', Icons.memory_rounded, Color(0xFF097A9B)),
      _TimetableLesson(6, '01:15 – 02:00', 'Library', 'Mrs. Joseph',
          'Main Library', Icons.local_library_rounded, Color(0xFF6D4AFF)),
    ],
    DateTime.friday: [
      _TimetableLesson(1, '08:30 – 09:15', 'Mathematics', 'Ms. Rao', 'Room 204',
          Icons.calculate_rounded, Color(0xFF3157C8)),
      _TimetableLesson(2, '09:15 – 10:00', 'English', 'Ms. Wilson', 'Room 204',
          Icons.menu_book_rounded, Color(0xFF8A43C6)),
      _TimetableLesson(3, '10:20 – 11:05', 'Social Studies', 'Ms. Khan',
          'Room 204', Icons.public_rounded, Color(0xFFD57912)),
      _TimetableLesson(4, '11:05 – 11:50', 'Science', 'Mr. Sharma', 'Room 204',
          Icons.science_rounded, Color(0xFF07966C)),
      _TimetableLesson(5, '12:30 – 01:15', 'Hindi', 'Mrs. Verma', 'Room 204',
          Icons.translate_rounded, Color(0xFFDB2777)),
      _TimetableLesson(6, '01:15 – 02:00', 'Life Skills', 'Ms. Nisha',
          'Activity Room', Icons.psychology_rounded, Color(0xFFE56B38)),
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(DateTime.now());
  }

  DateTime get _weekStart =>
      _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  bool _isHoliday(DateTime date) =>
      (date.month == 8 && date.day == 15) ||
      (date.month == 10 && date.day == 2) ||
      (date.month == 12 && date.day == 25);

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025, 6),
      lastDate: DateTime(2027, 4, 30),
      helpText: 'Select timetable date',
    );
    if (selected != null && mounted) {
      setState(() => _selectedDate = DateUtils.dateOnly(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lessons = _isHoliday(_selectedDate)
        ? const <_TimetableLesson>[]
        : _weeklyLessons[_selectedDate.weekday] ?? const <_TimetableLesson>[];
    final weekDays =
        List.generate(7, (index) => _weekStart.add(Duration(days: index)));
    final today = DateUtils.dateOnly(DateTime.now());
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: Text('Class timetable'),
        actions: [
          IconButton(
            tooltip: 'Open calendar',
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _TimetableHero(
            selectedDate: _selectedDate,
            lessonCount: lessons.length,
            isToday: _sameDay(_selectedDate, today),
          ),
          const SizedBox(height: 18),
          _TimetableWeekPicker(
            weekDays: weekDays,
            selectedDate: _selectedDate,
            today: today,
            onSelect: (date) => setState(() => _selectedDate = date),
            onPreviousWeek: () => setState(() => _selectedDate =
                _selectedDate.subtract(const Duration(days: 7))),
            onNextWeek: () => setState(() =>
                _selectedDate = _selectedDate.add(const Duration(days: 7))),
            onCalendar: _pickDate,
          ),
          const SizedBox(height: 21),
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('EEEE’s periods').format(_selectedDate),
                        style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
                    const SizedBox(height: 2),
                    Text(DateFormat('dd MMMM yyyy').format(_selectedDate),
                        style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                  ]),
            ),
            if (!_sameDay(_selectedDate, today))
              TextButton(
                onPressed: () => setState(() => _selectedDate = today),
                child: Text('Go to today'),
              ),
          ]),
          const SizedBox(height: 11),
          if (lessons.isEmpty)
            _NoTimetableState(
              isHoliday: _isHoliday(_selectedDate),
              isWeekend: _selectedDate.weekday >= DateTime.saturday,
            )
          else
            ...lessons.asMap().entries.expand((entry) {
              final widgets = <Widget>[
                _TimetableLessonCard(lesson: entry.value),
              ];
              if (entry.key == 1) {
                widgets.add(const _TimetableBreakRow(
                    icon: Icons.free_breakfast_rounded,
                    title: 'Morning break',
                    time: '10:00 – 10:20'));
              }
              if (entry.key == 3) {
                widgets.add(const _TimetableBreakRow(
                    icon: Icons.lunch_dining_rounded,
                    title: 'Lunch break',
                    time: '11:50 – 12:30'));
              }
              return widgets;
            }),
        ],
      ),
    );
  }
}

class _TimetableLesson {
  const _TimetableLesson(
    this.period,
    this.time,
    this.subject,
    this.teacher,
    this.room,
    this.icon,
    this.color,
  );
  final int period;
  final String time;
  final String subject;
  final String teacher;
  final String room;
  final IconData icon;
  final Color color;
}

class _TimetableHero extends StatelessWidget {
  const _TimetableHero({
    required this.selectedDate,
    required this.lessonCount,
    required this.isToday,
  });
  final DateTime selectedDate;
  final int lessonCount;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF182C4F), Color(0xFF205A8D), Color(0xFF168A8C)],
          ),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF205A8D).withValues(alpha: .23),
              blurRadius: 24,
              offset: const Offset(0, 11),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.calendar_view_day_rounded,
                  color: Colors.white, size: 26),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MARCUS’S SCHEDULE',
                        style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1)),
                    SizedBox(height: 3),
                    Text('Grade 11 · Section B',
                        style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white)),
                  ]),
            ),
            if (isToday)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF70E0C0).withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text('TODAY',
                    style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Color(0xFF8DF0D3))),
              ),
          ]),
          const SizedBox(height: 19),
          Text(DateFormat('EEEE').format(selectedDate),
              style: TextStyleHelper.instance.heading25BlackPlusJakartaSans.copyWith(color: Colors.white)),
          Text(DateFormat('dd MMMM yyyy').format(selectedDate),
              style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white60)),
          const SizedBox(height: 17),
          Row(children: [
            _TimetableHeroDetail(
                icon: Icons.format_list_numbered_rounded,
                text: '$lessonCount periods'),
            const SizedBox(width: 18),
            if (lessonCount > 0)
              const _TimetableHeroDetail(
                  icon: Icons.schedule_rounded, text: '8:30 AM – 2:00 PM'),
          ]),
        ]),
      );
}

class _TimetableHeroDetail extends StatelessWidget {
  const _TimetableHeroDetail({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: const Color(0xFFAED8F1), size: 16),
        const SizedBox(width: 5),
        Text(text,
            style: TextStyleHelper.instance.body10BoldPlusJakartaSans.copyWith(color: Colors.white70)),
      ]);
}

class _TimetableWeekPicker extends StatelessWidget {
  const _TimetableWeekPicker({
    required this.weekDays,
    required this.selectedDate,
    required this.today,
    required this.onSelect,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.onCalendar,
  });
  final List<DateTime> weekDays;
  final DateTime selectedDate;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onCalendar;

  bool _same(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFE2E5E9)),
        ),
        child: Column(children: [
          Row(children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onPreviousWeek,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                '${DateFormat('dd MMM').format(weekDays.first)} – ${DateFormat('dd MMM yyyy').format(weekDays.last)}',
                textAlign: TextAlign.center,
                style:
                    TextStyleHelper.instance.body12BlackPlusJakartaSans,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onNextWeek,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Choose date',
              onPressed: onCalendar,
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
            ),
          ]),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weekDays.map((date) {
              final selected = _same(date, selectedDate);
              final isToday = _same(date, today);
              final weekend = date.weekday >= DateTime.saturday;
              return InkWell(
                onTap: () => onSelect(date),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 170),
                  width: 42,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF205A8D)
                        : isToday
                            ? const Color(0xFFE7F4F7)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(children: [
                    Text(DateFormat('E').format(date).substring(0, 1),
                        style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: selected
                                ? Colors.white70
                                : weekend
                                    ? const Color(0xFFD14A45)
                                    : const Color(0xFF64748B))),
                    const SizedBox(height: 4),
                    Text('${date.day}',
                        style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(color: selected
                                ? Colors.white
                                : const Color(0xFF1E293B))),
                  ]),
                ),
              );
            }).toList(),
          ),
        ]),
      );
}

class _TimetableLessonCard extends StatelessWidget {
  const _TimetableLessonCard({required this.lesson});
  final _TimetableLesson lesson;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE4E6EA)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .025),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(children: [
          Container(
            width: 48,
            height: 60,
            decoration: BoxDecoration(
              color: lesson.color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(15),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${lesson.period}',
                  style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: lesson.color, height: 1)),
              const SizedBox(height: 3),
              Text('PERIOD',
                  style: TextStyleHelper.instance.body7BlackPlusJakartaSans.copyWith(color: lesson.color)),
            ]),
          ),
          const SizedBox(width: 12),
          Container(
            width: 4,
            height: 44,
            decoration: BoxDecoration(
              color: lesson.color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(lesson.icon, color: lesson.color, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(lesson.subject,
                      style: TextStyleHelper.instance.body14BlackPlusJakartaSans),
                ),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.person_outline_rounded,
                    color: Color(0xFF94A3B8), size: 14),
                const SizedBox(width: 4),
                Text(lesson.teacher,
                    style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                const SizedBox(width: 10),
                const Icon(Icons.location_on_outlined,
                    color: Color(0xFF94A3B8), size: 14),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(lesson.room,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                ),
              ]),
            ]),
          ),
          const SizedBox(width: 8),
          Text(lesson.time.replaceAll(' – ', '\n'),
              textAlign: TextAlign.right,
              style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFF475569), height: 1.5)),
        ]),
      );
}

class _TimetableBreakRow extends StatelessWidget {
  const _TimetableBreakRow({
    required this.icon,
    required this.title,
    required this.time,
  });
  final IconData icon;
  final String title;
  final String time;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 11),
        child: Row(children: [
          Expanded(child: Divider()),
          const SizedBox(width: 9),
          Icon(icon, color: const Color(0xFF94A3B8), size: 16),
          const SizedBox(width: 5),
          Text('$title  ·  $time',
              style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          const SizedBox(width: 9),
          Expanded(child: Divider()),
        ]),
      );
}

class _NoTimetableState extends StatelessWidget {
  const _NoTimetableState({
    required this.isHoliday,
    required this.isWeekend,
  });
  final bool isHoliday;
  final bool isWeekend;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 38),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE4E6EA)),
        ),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
                color: Color(0xFFE7F4F7), shape: BoxShape.circle),
            child: Icon(
              isHoliday ? Icons.celebration_rounded : Icons.weekend_rounded,
              color: const Color(0xFF168A8C),
              size: 31,
            ),
          ),
          const SizedBox(height: 12),
          Text(isHoliday ? 'School holiday' : 'No classes scheduled',
              style:
                  TextStyleHelper.instance.body16BlackPlusJakartaSans),
          const SizedBox(height: 4),
          Text(
            isHoliday
                ? 'There is no regular timetable for this holiday.'
                : isWeekend
                    ? 'Enjoy the weekend. Select another date to view classes.'
                    : 'The school has not published periods for this date.',
            textAlign: TextAlign.center,
            style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.4),
          ),
        ]),
      );
}

