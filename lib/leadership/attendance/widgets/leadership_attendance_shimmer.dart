import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipAttendanceShimmer extends StatelessWidget {
  const LeadershipAttendanceShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 130, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: const [
              Expanded(child: ShimmerStatCard(height: 90)),
              SizedBox(width: AppDimensions.spacingMd),
              Expanded(child: ShimmerStatCard(height: 90)),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          const ShimmerCard(height: 200, borderRadius: AppDimensions.radiusXl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(3, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
            child: ShimmerCard(height: 80, borderRadius: AppDimensions.radiusLg),
          )),
        ],
      ),
    );
  }
}
