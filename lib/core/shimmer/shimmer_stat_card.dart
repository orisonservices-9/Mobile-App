import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';
import 'shimmer_box.dart';
import 'shimmer_circle.dart';
import 'shimmer_text.dart';

/// Stat/Metric card shimmer skeleton for dashboard KPI grids.
class ShimmerStatCard extends StatelessWidget {
  const ShimmerStatCard({
    super.key,
    this.height = 96.0,
    this.hasIcon = true,
  });

  final double height;
  final bool hasIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: AppDimensions.paddingCardSm,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDimensions.borderRadiusXl,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (hasIcon) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const ShimmerCircle(size: 24),
                ShimmerBox(width: 40, height: 12, borderRadius: AppDimensions.borderRadiusSm),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSm),
          ],
          const ShimmerText(width: 60, height: 18),
          const SizedBox(height: AppDimensions.spacingXxs),
          const ShimmerText(width: 80, height: 11),
        ],
      ),
    );
  }
}
