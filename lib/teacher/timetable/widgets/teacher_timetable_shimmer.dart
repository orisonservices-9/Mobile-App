import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';

class TeacherTimetableShimmer extends StatelessWidget {
  const TeacherTimetableShimmer({super.key});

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

            // Week selector picker
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                6,
                (_) => const ShimmerBox(
                  width: 46,
                  height: 56,
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Timetable period cards list
            ShimmerList(
              itemCount: 4,
              separatorHeight: 10,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 18,
                child: SizedBox(height: 85, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
