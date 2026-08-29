import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class LeadershipAcademicsShimmer extends StatelessWidget {
  const LeadershipAcademicsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top hero standing metrics card
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 180, width: double.infinity),
            ),
            const SizedBox(height: 20),

            // Tab bar switcher
            Row(
              children: const [
                ShimmerBox(width: 80, height: 32, borderRadius: 20),
                SizedBox(width: 8),
                ShimmerBox(width: 120, height: 32, borderRadius: 20),
                SizedBox(width: 8),
                ShimmerBox(width: 100, height: 32, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 20),

            // Performance list cards
            ShimmerList(
              itemCount: 3,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 100, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
