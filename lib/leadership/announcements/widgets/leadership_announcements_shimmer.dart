import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipAnnouncementsShimmer extends StatelessWidget {
  const LeadershipAnnouncementsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 130, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ShimmerCard(height: 120, borderRadius: AppDimensions.radiusXl),
          )),
        ],
      ),
    );
  }
}
