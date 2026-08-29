import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class TeacherAttendanceShimmer extends StatelessWidget {
  const TeacherAttendanceShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top overview metrics
            const ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 90, width: double.infinity),
            ),
            const SizedBox(height: 20),

            // Students registry header
            const ShimmerText(width: 140, height: 18),
            const SizedBox(height: 12),

            // List of students with present/absent buttons skeleton
            ShimmerList(
              itemCount: 5,
              separatorHeight: 10,
              itemBuilder: (_, __) => ShimmerCard(
                borderRadius: 18,
                child: Row(
                  children: const [
                    ShimmerBox(width: 40, height: 40, borderRadius: 20),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerText(width: 120, height: 14),
                          SizedBox(height: 4),
                          ShimmerText(width: 60, height: 10),
                        ],
                      ),
                    ),
                    ShimmerBox(width: 60, height: 32, borderRadius: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
