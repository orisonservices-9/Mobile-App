import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class FeesShimmer extends StatelessWidget {
  const FeesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header titles
            const ShimmerText(width: 160, height: 22),
            const SizedBox(height: 5),
            const ShimmerText(width: 240, height: 13),
            const SizedBox(height: 16),

            // Fee summary hero card
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 140, width: double.infinity),
            ),
            const SizedBox(height: 20),

            // Category sections and fee card rows
            const ShimmerText(width: 140, height: 16),
            const SizedBox(height: 10),
            ShimmerList(
              itemCount: 3,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 120, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
