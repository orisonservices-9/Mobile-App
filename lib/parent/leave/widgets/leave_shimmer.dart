import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class LeaveShimmer extends StatelessWidget {
  const LeaveShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & stats row
            const ShimmerText(width: 140, height: 22),
            const SizedBox(height: 16),

            // Form inputs block placeholder
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 220, width: double.infinity),
            ),
            const SizedBox(height: 24),

            // Leave requests history list
            const ShimmerText(width: 160, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 3,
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
