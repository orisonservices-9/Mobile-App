import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_grid.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class TeacherHomeShimmer extends StatelessWidget {
  const TeacherHomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting & metrics summary
            const ShimmerText(width: 140, height: 11),
            const SizedBox(height: 5),
            const ShimmerText(width: 180, height: 23),
            const SizedBox(height: 16),

            // Metrics overview cards row
            Row(
              children: const [
                Expanded(child: ShimmerCard(borderRadius: 20, child: SizedBox(height: 90))),
                SizedBox(width: 10),
                Expanded(child: ShimmerCard(borderRadius: 20, child: SizedBox(height: 90))),
                SizedBox(width: 10),
                Expanded(child: ShimmerCard(borderRadius: 20, child: SizedBox(height: 90))),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions section
            const ShimmerText(width: 120, height: 18),
            const SizedBox(height: 12),
            ShimmerGrid(
              itemCount: 4,
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(),
              ),
            ),
            const SizedBox(height: 24),

            // Assigned classes list
            const ShimmerText(width: 150, height: 18),
            const SizedBox(height: 12),
            ShimmerList(
              itemCount: 2,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 22,
                child: SizedBox(height: 120, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
