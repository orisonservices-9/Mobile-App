import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:orison_parent_app/teacher/core/models/teacher_models.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

class ClassCard extends StatelessWidget {
  const ClassCard({
    super.key,
    required this.item,
    required this.onAttendancePressed,
    required this.onStudentsPressed,
  });

  final TeacherClass item;
  final VoidCallback? onAttendancePressed;
  final VoidCallback onStudentsPressed;

  @override
  Widget build(BuildContext context) {
    final attendanceLabel = item.canTakeAttendance
        ? item.attendanceMarked
            ? 'Marked'
            : 'Your duty'
        : 'Not assigned';
    final attendanceColor = item.canTakeAttendance
        ? item.attendanceMarked
            ? const Color(0xFF00A878)
            : const Color(0xFFE89718)
        : AppColors.muted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF3FF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.science_rounded,
                  color: AppColors.teacherAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
                    ),
                    Text(
                      '${item.subjects.join(' · ')}  •  ${item.room}',
                      style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              StatusPill(
                text: attendanceLabel,
                color: attendanceColor,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: ClassMetric(
                  value: '${item.studentCount}',
                  label: 'Students',
                ),
              ),
              Expanded(
                child: ClassMetric(
                  value: '${item.average.toStringAsFixed(1)}%',
                  label: 'Class average',
                ),
              ),
              Expanded(
                child: ClassMetric(
                  value: item.canTakeAttendance
                      ? item.attendanceMarked
                          ? 'Done'
                          : 'Open'
                      : 'View only',
                  label: 'Attendance',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: item.canTakeAttendance ? onAttendancePressed : null,
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: Text('Attendance'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onStudentsPressed,
                  icon: const Icon(Icons.groups_rounded, size: 18),
                  label: Text('Students'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ClassMetric extends StatelessWidget {
  const ClassMetric({super.key, required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.muted),
          ),
        ],
      );
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: color),
        ),
      );
}
