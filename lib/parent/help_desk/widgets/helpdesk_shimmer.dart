import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class HelpdeskShimmer extends StatelessWidget {
  const HelpdeskShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & action descriptions
            const ShimmerText(width: 130, height: 22),
            const SizedBox(height: 5),
            const ShimmerText(width: 260, height: 12),
            const SizedBox(height: 16),

            // Help request submit categories row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                ShimmerBox(width: 100, height: 90, borderRadius: 20),
                ShimmerBox(width: 100, height: 90, borderRadius: 20),
                ShimmerBox(width: 100, height: 90, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 24),

            // Open requests list
            const ShimmerText(width: 150, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 3,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 110, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
