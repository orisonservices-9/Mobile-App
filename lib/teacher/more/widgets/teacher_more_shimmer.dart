import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class TeacherMoreShimmer extends StatelessWidget {
  const TeacherMoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(height: 100, borderRadius: AppDimensions.radiusXl),
          const SizedBox(height: AppDimensions.spacingXl),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: List.generate(8, (index) => const ShimmerCard(borderRadius: AppDimensions.radiusLg)),
          ),
        ],
      ),
    );
  }
}
