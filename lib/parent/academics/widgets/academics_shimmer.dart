import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class AcademicsShimmer extends StatelessWidget {
  const AcademicsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerText(width: 180, height: 22),
                    SizedBox(height: 5),
                    ShimmerText(width: 220, height: 12),
                  ],
                ),
                ShimmerBox(width: 60, height: 24, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 12),

            // Hero standing metrics card
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 180, width: double.infinity),
            ),
            const SizedBox(height: 22),

            // Highlights
            const ShimmerText(width: 180, height: 18),
            const SizedBox(height: 10),
            ShimmerList(
              itemCount: 2,
              separatorHeight: 10,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 18,
                child: SizedBox(height: 80),
              ),
            ),
            const SizedBox(height: 22),

            // Subject progress header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                ShimmerText(width: 140, height: 18),
                ShimmerText(width: 80, height: 11),
              ],
            ),
            const SizedBox(height: 10),

            // Subject list
            ShimmerList(
              itemCount: 4,
              separatorHeight: 9,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 18,
                child: SizedBox(height: 100),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
