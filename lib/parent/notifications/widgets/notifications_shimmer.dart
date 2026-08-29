import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class NotificationsShimmer extends StatelessWidget {
  const NotificationsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Spotlight banner
          const ShimmerCard(
            height: 140,
            borderRadius: AppDimensions.radiusXxl,
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          // Filter chips row
          Row(
            children: List.generate(4, (index) => Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ShimmerBox(
                width: 70,
                height: 32,
                borderRadius: AppDimensions.borderRadiusFull,
              ),
            )),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          // Notice cards
          ...List.generate(4, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: ShimmerCard(
              height: 110,
              borderRadius: AppDimensions.radiusXl,
            ),
          )),
        ],
      ),
    );
  }
}
