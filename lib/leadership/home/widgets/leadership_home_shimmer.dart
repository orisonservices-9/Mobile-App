import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_grid.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class LeadershipHomeShimmer extends StatelessWidget {
  const LeadershipHomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Executive header greeting
            const ShimmerText(width: 140, height: 11),
            const SizedBox(height: 5),
            const ShimmerText(width: 220, height: 23),
            const SizedBox(height: 16),

            // Pulse panel / Alerts box
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 85, width: double.infinity),
            ),
            const SizedBox(height: 22),

            // Stats grid (4 executive metrics)
            const ShimmerText(width: 150, height: 18),
            const SizedBox(height: 12),
            ShimmerGrid(
              itemCount: 4,
              crossAxisCount: 2,
              childAspectRatio: 1.35,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(),
              ),
            ),
            const SizedBox(height: 22),

            // Approvals quick preview
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 100, width: double.infinity),
            ),
            const SizedBox(height: 22),

            // Branch snapshot compare card
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 130, width: double.infinity),
            ),
            const SizedBox(height: 22),

            // Calendar schedule listing header & cards list
            const ShimmerText(width: 160, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 2,
              separatorHeight: 10,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 18,
                child: SizedBox(height: 70, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
