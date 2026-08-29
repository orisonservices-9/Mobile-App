import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/shimmer/shimmer.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

class ParentSettingsShimmer extends StatelessWidget {
  const ParentSettingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenHorizontal),
        children: [
          const ShimmerCard(
            height: 110,
            borderRadius: AppDimensions.radiusXl,
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          ...List.generate(5, (index) => const Padding(
            padding: EdgeInsets.only(bottom: AppDimensions.spacingSm),
            child: ShimmerListTile(
              leadingSize: 40,
              titleWidth: 130,
              subtitleWidth: 180,
              trailingWidth: 40,
            ),
          )),
        ],
      ),
    );
  }
}
