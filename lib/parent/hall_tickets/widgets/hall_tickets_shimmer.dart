import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class HallTicketsShimmer extends StatelessWidget {
  const HallTicketsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(
            height: 260,
            borderRadius: AppDimensions.radiusXxl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          const ShimmerSection(titleWidth: 140, subtitleWidth: 200),
          const SizedBox(height: AppDimensions.spacingMd),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
            child: ShimmerCard(
              height: 70,
              borderRadius: AppDimensions.radiusLg,
            ),
          )),
          const SizedBox(height: AppDimensions.spacingLg),
          const ShimmerButton(height: 50),
        ],
      ),
    );
  }
}
