import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:orison_parent_app/teacher/core/models/teacher_models.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

class PerformanceStudentCard extends StatelessWidget {
  const PerformanceStudentCard({
    super.key,
    required this.student,
    required this.subjects,
  });

  final TeacherStudent student;
  final List<String> subjects;

  @override
  Widget build(BuildContext context) {
    final needsSupport = student.status == 'Needs support' ||
        student.performance < 65 ||
        student.attendance < 75;
    final color = needsSupport ? AppColors.primary : AppColors.green;
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE1E5EC)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: .1),
                child: Text(
                  student.name.substring(0, 1),
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
                    ),
                    Text(
                      'Roll ${student.roll} · Attendance ${student.attendance}%',
                      style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              StatusTag(
                text: needsSupport ? 'Needs help' : student.status,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...subjects.map((subject) {
            final score = student.subjectScores[subject] ?? student.performance;
            final scoreColor = score < 65 ? AppColors.primary : AppColors.teacherAccent;
            return Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 118,
                    child: Text(
                      subject,
                      style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFE8ECF2),
                        color: scoreColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  SizedBox(
                    width: 35,
                    child: Text(
                      '${score.round()}%',
                      textAlign: TextAlign.right,
                      style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans.copyWith(color: scoreColor),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class StatusTag extends StatelessWidget {
  const StatusTag({super.key, required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),
        ),
      );
}
