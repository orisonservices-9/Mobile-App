import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class LeadershipStaffShimmer extends StatelessWidget {
  const LeadershipStaffShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Staff summary statistics grid
            Row(
              children: const [
                Expanded(child: ShimmerCard(borderRadius: 18, child: SizedBox(height: 90))),
                SizedBox(width: 8),
                Expanded(child: ShimmerCard(borderRadius: 18, child: SizedBox(height: 90))),
                SizedBox(width: 8),
                Expanded(child: ShimmerCard(borderRadius: 18, child: SizedBox(height: 90))),
              ],
            ),
            const SizedBox(height: 20),

            // Substitution gaps list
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
