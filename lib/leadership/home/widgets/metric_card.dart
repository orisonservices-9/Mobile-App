import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

class ExecutiveMetricCard extends StatelessWidget {
  const ExecutiveMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.trend,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String trend;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E9F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: color, size: 19),
                ),
                const Spacer(),
                const Icon(Icons.more_horiz_rounded, color: Color(0xFFBBC2CE)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 5),
            Text(
              trend,
              style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(color: color),
            ),
          ],
        ),
      );
}
