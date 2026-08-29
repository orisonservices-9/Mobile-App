import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class ExamComparisonShimmer extends StatelessWidget {
  const ExamComparisonShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerSection(titleWidth: 160, subtitleWidth: 220),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: const [
              Expanded(child: ShimmerBox(height: 48, borderRadius: AppDimensions.borderRadiusMd)),
              SizedBox(width: AppDimensions.spacingMd),
              Expanded(child: ShimmerBox(height: 48, borderRadius: AppDimensions.borderRadiusMd)),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          // Chart placeholder
          const ShimmerCard(
            height: 220,
            borderRadius: AppDimensions.radiusXl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          // Subject comparison table rows
          ...List.generate(5, (index) => const ShimmerListTile(
            leadingSize: 36,
            titleWidth: 110,
            subtitleWidth: 70,
            trailingWidth: 40,
          )),
        ],
      ),
    );
  }
}
