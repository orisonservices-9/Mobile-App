import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class LeadershipAdmissionsShimmer extends StatelessWidget {
  const LeadershipAdmissionsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admissions stats row cards
            Row(
              children: const [
                Expanded(child: ShimmerCard(borderRadius: 20, child: SizedBox(height: 90))),
                SizedBox(width: 10),
                Expanded(child: ShimmerCard(borderRadius: 20, child: SizedBox(height: 90))),
              ],
            ),
            const SizedBox(height: 20),

            // Admission funnel preview placeholder
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 180, width: double.infinity),
            ),
            const SizedBox(height: 22),

            // Lead follow-up updates listing
            const ShimmerText(width: 160, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 3,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 80, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
