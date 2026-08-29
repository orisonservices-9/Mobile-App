import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class HomeworkShimmer extends StatelessWidget {
  const HomeworkShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Homework hero stats header
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 120, width: double.infinity),
            ),
            const SizedBox(height: 18),

            // Tab bar selector
            Row(
              children: const [
                ShimmerBox(width: 80, height: 32, borderRadius: 20),
                SizedBox(width: 8),
                ShimmerBox(width: 90, height: 32, borderRadius: 20),
                SizedBox(width: 8),
                ShimmerBox(width: 80, height: 32, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 18),

            // Homework card items list
            ShimmerList(
              itemCount: 4,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 130, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
