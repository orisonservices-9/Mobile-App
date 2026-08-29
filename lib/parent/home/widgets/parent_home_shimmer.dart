import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_circle.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_grid.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class ParentHomeShimmer extends StatelessWidget {
  const ParentHomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header greeting area
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerText(width: 80, height: 11),
                      SizedBox(height: 6),
                      ShimmerText(width: 160, height: 23),
                      SizedBox(height: 6),
                      ShimmerText(width: 200, height: 13),
                    ],
                  ),
                ),
                const ShimmerBox(width: 46, height: 46, borderRadius: 15),
              ],
            ),
            const SizedBox(height: 16),

            // Premium student card placeholder
            const ShimmerCard(
              borderRadius: 27,
              child: SizedBox(
                height: 180,
                width: double.infinity,
              ),
            ),
            const SizedBox(height: 24),

            // Quick Access header & grid
            const ShimmerText(width: 100, height: 18),
            const SizedBox(height: 12),
            ShimmerGrid(
              itemCount: 6,
              crossAxisCount: 2,
              childAspectRatio: .78,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 14.0,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 24,
                child: SizedBox(),
              ),
            ),
            const SizedBox(height: 22),

            // Today at school section
            const ShimmerText(width: 120, height: 18),
            const SizedBox(height: 10),
            const ShimmerCard(
              borderRadius: 27,
              child: SizedBox(
                height: 80,
                width: double.infinity,
              ),
            ),
            const SizedBox(height: 18),

            // Latest notice section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                ShimmerText(width: 110, height: 18),
                ShimmerText(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: 6),
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(
                height: 110,
                width: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
