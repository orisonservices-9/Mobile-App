import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class LeadershipApprovalsShimmer extends StatelessWidget {
  const LeadershipApprovalsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerText(width: 150, height: 22),
            const SizedBox(height: 5),
            const ShimmerText(width: 240, height: 12),
            const SizedBox(height: 16),
            ShimmerList(
              itemCount: 4,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 140, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
