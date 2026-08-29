import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class TeacherLeaveShimmer extends StatelessWidget {
  const TeacherLeaveShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Leave overview card placeholders
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 120, width: double.infinity),
            ),
            const SizedBox(height: 20),

            // Form label / headers
            const ShimmerText(width: 130, height: 18),
            const SizedBox(height: 12),

            // Input form skeleton block
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 240, width: double.infinity),
            ),
            const SizedBox(height: 24),

            // History header & listing
            const ShimmerText(width: 140, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 2,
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
