import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class TeacherInsightsShimmer extends StatelessWidget {
  const TeacherInsightsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerText(width: 150, height: 22),
                    SizedBox(height: 5),
                    ShimmerText(width: 200, height: 12),
                  ],
                ),
                ShimmerBox(width: 60, height: 24, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 16),

            // Hero stand metrics card
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 160, width: double.infinity),
            ),
            const SizedBox(height: 22),

            // Student performance list
            const ShimmerText(width: 140, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 4,
              separatorHeight: 10,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 18,
                child: SizedBox(height: 80, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
