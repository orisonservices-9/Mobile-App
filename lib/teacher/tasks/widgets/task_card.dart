import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:orison_parent_app/teacher/core/models/teacher_models.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

class PriorityTasksPanel extends StatelessWidget {
  const PriorityTasksPanel({super.key, required this.tasks});
  final List<TeacherTask> tasks;

  @override
  Widget build(BuildContext context) {
    final open = tasks.where((item) => !item.completed).take(3).toList();
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFFFD66B),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Priority actions',
                style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...open.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: task.priority == 'Urgent'
                            ? const Color(0xFFFF6B72)
                            : const Color(0xFFFFD66B),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white),
                      ),
                    ),
                    Text(
                      task.dueLabel,
                      style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFFBCC8DE)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class TeacherTaskCard extends StatelessWidget {
  const TeacherTaskCard({
    super.key,
    required this.task,
    required this.onTap,
  });

  final TeacherTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          task.completed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: task.completed ? const Color(0xFF00A878) : AppColors.primary,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.completed ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text('Due: ${task.dueLabel} · Priority: ${task.priority}'),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
