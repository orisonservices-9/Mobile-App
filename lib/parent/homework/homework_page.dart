import 'package:orison_parent_app/parent/homework/widgets/homework_shimmer.dart';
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

class HomeworkPage extends StatefulWidget {
  const HomeworkPage({super.key});

  @override
  State<HomeworkPage> createState() => _HomeworkPageState();
}

class _HomeworkPageState extends State<HomeworkPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: AppBar(title: Text('Homework')),
        body: BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {
          final ready = state as ParentReady;
          final all = [...ready.data.homework]..sort((a, b) {
              if (a.completed != b.completed) return a.completed ? 1 : -1;
              return a.dueDate.compareTo(b.dueDate);
            });
          final pending = all.where((item) => !item.completed).length;
          final completed = all.length - pending;
          final visible = all.where((item) {
            if (_filter == 1) return !item.completed;
            if (_filter == 2) return item.completed;
            return true;
          }).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _HomeworkHero(
                total: all.length,
                pending: pending,
                completed: completed,
              ),
              const SizedBox(height: 20),
              _HomeworkFilterBar(
                selected: _filter,
                all: all.length,
                pending: pending,
                done: completed,
                onSelected: (value) => setState(() => _filter = value),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: Text(
                    _filter == 1
                        ? 'Pending assignments'
                        : _filter == 2
                            ? 'Completed assignments'
                            : 'All assigned homework',
                    style: TextStyleHelper.instance.title17BlackPlusJakartaSans,
                  ),
                ),
                Text('${visible.length} tasks',
                    style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              ]),
              const SizedBox(height: 11),
              if (visible.isEmpty)
                const _HomeworkEmptyState()
              else
                ...visible.map(
                  (homework) => _HomeworkAssignmentCard(
                    homework: homework,
                    onStatusChanged: (completed) =>
                        context.read<ParentBloc>().add(HomeworkStatusChanged(
                              homeworkId: homework.id,
                              completed: completed,
                            )),
                  ),
                ),
            ],
          );
        }),
      );
}

class _HomeworkHero extends StatelessWidget {
  const _HomeworkHero({
    required this.total,
    required this.pending,
    required this.completed,
  });
  final int total;
  final int pending;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2140), Color(0xFF3844A0), Color(0xFF7A4DD8)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3844A0).withValues(alpha: .23),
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
            child: const Icon(Icons.edit_note_rounded,
                color: Colors.white, size: 27),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MARCUS’S HOMEWORK',
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1)),
              SizedBox(height: 3),
              Text('Assignment tracker',
                  style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: Colors.white)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              Icon(Icons.sync_rounded, color: Color(0xFFBBD3FF), size: 13),
              SizedBox(width: 4),
              Text('School synced',
                  style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Colors.white)),
            ]),
          ),
        ]),
        const SizedBox(height: 21),
        Row(children: [
          Text('$completed of $total completed',
              style: TextStyleHelper.instance.body14ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
          const Spacer(),
          Text('${(progress * 100).round()}%',
              style: const TextStyle(
                  color: Color(0xFFCCDDFF), fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF75E6BD)),
          ),
        ),
        const SizedBox(height: 17),
        Row(children: [
          Expanded(
            child: _HomeworkHeroMetric(
              icon: Icons.pending_actions_rounded,
              value: '$pending',
              label: 'Pending',
              color: const Color(0xFFFFD166),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _HomeworkHeroMetric(
              icon: Icons.task_alt_rounded,
              value: '$completed',
              label: 'Done',
              color: const Color(0xFF75E6BD),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _HomeworkHeroMetric extends StatelessWidget {
  const _HomeworkHeroMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(value,
              style: TextStyleHelper.instance.title17BlackPlusJakartaSans.copyWith(color: Colors.white)),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white60)),
        ]),
      );
}

class _HomeworkFilterBar extends StatelessWidget {
  const _HomeworkFilterBar({
    required this.selected,
    required this.all,
    required this.pending,
    required this.done,
    required this.onSelected,
  });
  final int selected;
  final int all;
  final int pending;
  final int done;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFEDEEF2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(children: [
          _HomeworkFilter(
            label: 'All',
            count: all,
            selected: selected == 0,
            onTap: () => onSelected(0),
          ),
          _HomeworkFilter(
            label: 'Pending',
            count: pending,
            selected: selected == 1,
            onTap: () => onSelected(1),
          ),
          _HomeworkFilter(
            label: 'Done',
            count: done,
            selected: selected == 2,
            onTap: () => onSelected(2),
          ),
        ]),
      );
}

class _HomeworkFilter extends StatelessWidget {
  const _HomeworkFilter({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Text('$label  $count',
                textAlign: TextAlign.center,
                style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: selected
                        ? const Color(0xFF252943)
                        : const Color(0xFF64748B), fontWeight: selected ? FontWeight.w900 : FontWeight.w700)),
          ),
        ),
      );
}

class _HomeworkAssignmentCard extends StatelessWidget {
  const _HomeworkAssignmentCard({
    required this.homework,
    required this.onStatusChanged,
  });
  final Homework homework;
  final ValueChanged<bool> onStatusChanged;

  (Color, IconData) get _style => switch (homework.subject) {
        'Mathematics' => (const Color(0xFF3157C8), Icons.calculate_rounded),
        'Science' => (const Color(0xFF07966C), Icons.science_rounded),
        'English' => (const Color(0xFF8A43C6), Icons.menu_book_rounded),
        'Social Studies' => (const Color(0xFFD57912), Icons.public_rounded),
        _ => (const Color(0xFF64748B), Icons.assignment_rounded),
      };

  String get _dueText {
    if (homework.completed) {
      final updated = homework.statusUpdatedAt;
      return updated == null
          ? 'Completed'
          : 'Marked done ${shortDate.format(updated)}';
    }
    final today = DateUtils.dateOnly(DateTime.now());
    final due = DateUtils.dateOnly(homework.dueDate);
    final days = due.difference(today).inDays;
    if (days < 0) {
      return 'Overdue by ${days.abs()} ${days.abs() == 1 ? 'day' : 'days'}';
    }
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    return 'Due ${shortDate.format(homework.dueDate)}';
  }

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _style;
    final today = DateUtils.dateOnly(DateTime.now());
    final overdue = !homework.completed &&
        DateUtils.dateOnly(homework.dueDate).isBefore(today);
    final statusColor = homework.completed
        ? const Color(0xFF07966C)
        : overdue
            ? const Color(0xFFD14A45)
            : const Color(0xFFD57912);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: homework.completed ? const Color(0xFFFCFDFC) : Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: homework.completed
              ? const Color(0xFFCDE9DE)
              : overdue
                  ? const Color(0xFFF0C2BE)
                  : const Color(0xFFE4E5EA),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .03),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(homework.subject.toUpperCase(),
                  style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: color, letterSpacing: .7)),
              const SizedBox(height: 3),
              Text(homework.title,
                  style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(height: 1.25)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
                homework.completed
                    ? 'DONE'
                    : overdue
                        ? 'OVERDUE'
                        : 'PENDING',
                style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: statusColor)),
          ),
        ]),
        const SizedBox(height: 13),
        Text(homework.instructions,
            style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF526173), height: 1.45)),
        const SizedBox(height: 13),
        Row(children: [
          const Icon(Icons.person_outline_rounded,
              color: Color(0xFF94A3B8), size: 15),
          const SizedBox(width: 5),
          Text(homework.teacher,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          const SizedBox(width: 13),
          const Icon(Icons.event_note_outlined,
              color: Color(0xFF94A3B8), size: 15),
          const SizedBox(width: 5),
          Expanded(
            child: Text('Assigned ${shortDate.format(homework.assignedDate)}',
                style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          ),
        ]),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            Icon(
                homework.completed
                    ? Icons.task_alt_rounded
                    : Icons.schedule_rounded,
                color: statusColor,
                size: 17),
            const SizedBox(width: 7),
            Expanded(
              child: Text(_dueText,
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: statusColor)),
            ),
            if (homework.completed)
              Row(children: [
                Icon(Icons.cloud_done_outlined,
                    color: Color(0xFF07966C), size: 14),
                SizedBox(width: 4),
                Text('Shared with school',
                    style: TextStyleHelper.instance.body8BoldPlusJakartaSans.copyWith(color: Color(0xFF07966C))),
              ]),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: homework.completed
              ? OutlinedButton.icon(
                  onPressed: () => onStatusChanged(false),
                  icon: const Icon(Icons.undo_rounded, size: 18),
                  label: Text('Mark as pending'),
                )
              : FilledButton.icon(
                  onPressed: () => onStatusChanged(true),
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3157C8)),
                  icon:
                      const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: Text('Mark as done'),
                ),
        ),
      ]),
    );
  }
}

class _HomeworkEmptyState extends StatelessWidget {
  const _HomeworkEmptyState();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(children: [
          Icon(Icons.task_alt_rounded, color: Color(0xFF07966C), size: 38),
          SizedBox(height: 10),
          Text('No assignments in this section',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ]),
      );
}

