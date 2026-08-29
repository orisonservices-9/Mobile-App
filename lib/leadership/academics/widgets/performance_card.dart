import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:orison_parent_app/leadership/core/models/leadership_models.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

class BranchSnapshot extends StatelessWidget {
  const BranchSnapshot({
    super.key,
    required this.data,
    required this.onTap,
  });

  final LeadershipSnapshot data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lowest = [...data.branches]
      ..sort((a, b) => a.health.compareTo(b.health));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE5E9F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(0xFFEEF3FF),
                  child: Icon(Icons.account_tree_rounded, color: AppColors.royal),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Branch performance',
                        style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
                      ),
                      Text(
                        'Compare health, attendance and collections',
                        style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: MiniValue(
                    label: 'Branches',
                    value: '${data.branches.length}',
                    color: AppColors.royal,
                  ),
                ),
                Expanded(
                  child: MiniValue(
                    label: 'Best health',
                    value:
                        '${data.branches.map((e) => e.health).reduce((a, b) => a > b ? a : b)}',
                    color: AppColors.green,
                  ),
                ),
                Expanded(
                  child: MiniValue(
                    label: 'Needs focus',
                    value: lowest.first.name.replaceAll(' Campus', ''),
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MiniValue extends StatelessWidget {
  const MiniValue({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),
          ),
        ],
      );
}
