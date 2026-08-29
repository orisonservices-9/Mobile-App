import 'package:flutter/material.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/app_shimmer.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_box.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_circle.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_card.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_list.dart';
import 'package:orison_parent_app/shared/widgets/shimmer/shimmer_text.dart';

class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Circular profile image placeholder
            const ShimmerCircle(size: 80),
            const SizedBox(height: 12),
            // Parent name text placeholder
            const ShimmerText(width: 160, height: 18),
            const SizedBox(height: 6),
            // Email details placeholder
            const ShimmerText(width: 220, height: 11),
            const SizedBox(height: 24),

            // Profile info cards listing
            ShimmerList(
              itemCount: 4,
              separatorHeight: 12,
              itemBuilder: (_, __) => const ShimmerCard(
                borderRadius: 20,
                child: SizedBox(height: 60, width: double.infinity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
