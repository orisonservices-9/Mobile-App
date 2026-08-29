import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class MoreShimmer extends StatelessWidget {
  const MoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(
            height: 100,
            borderRadius: AppDimensions.radiusXl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          const ShimmerSection(titleWidth: 100, subtitleWidth: 150),
          const SizedBox(height: AppDimensions.spacingMd),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: List.generate(8, (index) => const ShimmerCard(
              borderRadius: AppDimensions.radiusLg,
            )),
          ),
        ],
      ),
    );
  }
}
