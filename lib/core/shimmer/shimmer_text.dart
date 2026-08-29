import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

/// Shimmer placeholder specifically shaped like a line of text.
class ShimmerText extends StatelessWidget {
  const ShimmerText({
    super.key,
    this.width = 100.0,
    this.height = 14.0,
    this.borderRadius = 4.0,
  });

  final double width;
  final double height;
  final dynamic borderRadius;

  @override
  Widget build(BuildContext context) {
    BorderRadius effectiveBorderRadius;
    if (borderRadius is BorderRadius) {
      effectiveBorderRadius = borderRadius as BorderRadius;
    } else if (borderRadius is num) {
      effectiveBorderRadius =
          BorderRadius.circular((borderRadius as num).toDouble());
    } else {
      effectiveBorderRadius = AppDimensions.borderRadiusXs;
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: effectiveBorderRadius,
      ),
    );
  }
}
