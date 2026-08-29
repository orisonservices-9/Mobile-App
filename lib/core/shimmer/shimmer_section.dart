import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';
import 'shimmer_text.dart';

/// Section heading shimmer skeleton.
class ShimmerSection extends StatelessWidget {
  const ShimmerSection({
    super.key,
    this.titleWidth = 120.0,
    this.subtitleWidth = 180.0,
  });

  final double titleWidth;
  final double subtitleWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerText(width: titleWidth, height: 16),
        const SizedBox(height: AppDimensions.spacingXxs),
        ShimmerText(width: subtitleWidth, height: 11),
      ],
    );
  }
}
