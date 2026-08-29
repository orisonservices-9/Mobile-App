import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class LeadershipSettingsShimmer extends StatelessWidget {
  const LeadershipSettingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 110, borderRadius: AppDimensions.radiusXl),
          const SizedBox(height: AppDimensions.spacingXl),
          ...List.generate(5, (index) => const ShimmerListTile(
            leadingSize: 40,
            titleWidth: 140,
            subtitleWidth: 180,
            trailingWidth: 40,
          )),
        ],
      ),
    );
  }
}
