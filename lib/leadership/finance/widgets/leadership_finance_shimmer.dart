import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class LeadershipFinanceShimmer extends StatelessWidget {
  const LeadershipFinanceShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top hero statistics box
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 140, width: double.infinity),
            ),
            const SizedBox(height: 20),

            // Metrics indicators row
            Row(
              children: const [
                Expanded(child: ShimmerCard(borderRadius: 18, child: SizedBox(height: 80))),
                SizedBox(width: 8),
                Expanded(child: ShimmerCard(borderRadius: 18, child: SizedBox(height: 80))),
              ],
            ),
            const SizedBox(height: 22),

            // Collection breakdown details listing
            const ShimmerText(width: 150, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 3,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 90, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
