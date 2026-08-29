import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';
import 'shimmer_box.dart';
import 'shimmer_text.dart';

/// Form input field shimmer skeleton.
class ShimmerInput extends StatelessWidget {
  const ShimmerInput({
    super.key,
    this.labelWidth = 80.0,
    this.height = 50.0,
  });

  final double labelWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerText(width: labelWidth, height: 12),
        const SizedBox(height: AppDimensions.spacingSm),
        ShimmerBox(
          width: double.infinity,
          height: height,
          borderRadius: AppDimensions.borderRadiusMd,
        ),
      ],
    );
  }
}
