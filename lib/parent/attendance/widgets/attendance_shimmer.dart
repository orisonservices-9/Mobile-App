import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class AttendanceShimmer extends StatelessWidget {
  const AttendanceShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month selector block placeholder
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 80, width: double.infinity),
            ),
            const SizedBox(height: 16),

            // Statistics indicators row
            Row(
              children: const [
                Expanded(
                  child: ShimmerCard(
                    borderRadius: 18,
                    child: SizedBox(height: 70),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ShimmerCard(
                    borderRadius: 18,
                    child: SizedBox(height: 70),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ShimmerCard(
                    borderRadius: 18,
                    child: SizedBox(height: 70),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Calendar block grid placeholder
            const ShimmerText(width: 140, height: 18),
            const SizedBox(height: 12),
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(
                height: 280,
                width: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
