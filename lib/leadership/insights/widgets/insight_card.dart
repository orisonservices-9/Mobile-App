import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';
import 'package:orison_parent_app/leadership/core/models/leadership_models.dart';

class InsightDomainCard extends StatelessWidget {
  const InsightDomainCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.detail,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E9F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 47,
                height: 47,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(height: 1.3, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      );
}

class ExecutiveInsightCard extends StatelessWidget {
  const ExecutiveInsightCard({super.key, required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF8E8), Color(0xFFFFF1D1)],
          ),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFF5DBA0)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.auto_awesome_rounded, color: Color(0xFFB17A00)),
            SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Leadership insight',
                    style: TextStyleHelper.instance.title18BoldPlusJakartaSans,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Attendance and admissions are trending upward. Academic intervention in Grade 10-C and fee follow-up should remain this week’s priorities.',
                    style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(height: 1.45, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
