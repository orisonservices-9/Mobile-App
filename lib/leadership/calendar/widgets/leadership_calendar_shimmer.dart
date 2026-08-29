import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipCalendarShimmer extends StatelessWidget {
  const LeadershipCalendarShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 140, borderRadius: AppDimensions.radiusXxl),
          const SizedBox(height: AppDimensions.spacingLg),
          ...List.generate(5, (index) => const ShimmerListTile(
            leadingSize: 44,
            titleWidth: 140,
            subtitleWidth: 100,
            trailingWidth: 40,
          )),
        ],
      ),
    );
  }
}
