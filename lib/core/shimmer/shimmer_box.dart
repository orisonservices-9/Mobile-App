import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

/// Basic rectangular shimmer placeholder with customizable dimensions and border radius.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 8.0,
    this.color,
  });

  final double? width;
  final double height;
  final dynamic borderRadius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    BorderRadius effectiveBorderRadius;
    if (borderRadius is BorderRadius) {
      effectiveBorderRadius = borderRadius as BorderRadius;
    } else if (borderRadius is num) {
      effectiveBorderRadius =
          BorderRadius.circular((borderRadius as num).toDouble());
    } else {
      effectiveBorderRadius = AppDimensions.borderRadiusMd;
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: effectiveBorderRadius,
      ),
    );
  }
}
