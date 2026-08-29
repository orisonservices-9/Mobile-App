import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class TeacherHomeworkShimmer extends StatelessWidget {
  const TeacherHomeworkShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            ShimmerText(width: 160, height: 22),
            SizedBox(height: 5),
            ShimmerText(width: 240, height: 12),
            SizedBox(height: 16),
            ShimmerCard(
              borderRadius: 22,
              child: SizedBox(height: 400, width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
