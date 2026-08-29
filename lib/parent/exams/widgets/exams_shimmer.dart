import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class ExamsShimmer extends StatelessWidget {
  const ExamsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exams title
            const ShimmerText(width: 140, height: 22),
            const SizedBox(height: 5),
            const ShimmerText(width: 220, height: 12),
            const SizedBox(height: 16),

            // Exam series highlight box
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 100, width: double.infinity),
            ),
            const SizedBox(height: 20),

            // Exams subject cards list
            ShimmerList(
              itemCount: 4,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 18,
                child: SizedBox(height: 90, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
