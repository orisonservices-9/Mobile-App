import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class TransportShimmer extends StatelessWidget {
  const TransportShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transport header card (bus no, etc.)
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 90, width: double.infinity),
            ),
            const SizedBox(height: 16),

            // Journey toggle switcher
            Row(
              children: const [
                Expanded(child: ShimmerBox(width: 100, height: 42, borderRadius: 20)),
                SizedBox(width: 10),
                Expanded(child: ShimmerBox(width: 100, height: 42, borderRadius: 20)),
              ],
            ),
            const SizedBox(height: 16),

            // Journey status details card
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 120, width: double.infinity),
            ),
            const SizedBox(height: 18),

            // Map preview placeholder block
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 160, width: double.infinity),
            ),
            const SizedBox(height: 18),

            // Route stop timelines
            const ShimmerText(width: 150, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 3,
              separatorHeight: 12,
              itemBuilder: (_, __) => Row(
                children: const [
                  ShimmerBox(width: 12, height: 12, borderRadius: 6),
                  SizedBox(width: 12),
                  Expanded(
                    child: ShimmerCard(
                      borderRadius: 16,
                      child: SizedBox(height: 50),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
