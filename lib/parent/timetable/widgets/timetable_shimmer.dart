import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class TimetableShimmer extends StatelessWidget {
  const TimetableShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timetable summary top header
            const ShimmerCard(
              borderRadius: 24,
              child: SizedBox(height: 120, width: double.infinity),
            ),
            const SizedBox(height: 18),

            // Weekday picker row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                6,
                (_) => const ShimmerBox(width: 46, height: 56, borderRadius: 16),
              ),
            ),
            const SizedBox(height: 20),

            // Schedule period rows list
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
