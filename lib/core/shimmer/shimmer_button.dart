import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';
import 'shimmer_box.dart';

/// Button-shaped shimmer placeholder.
class ShimmerButton extends StatelessWidget {
  const ShimmerButton({
    super.key,
    this.width = double.infinity,
    this.height = 48.0,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return ShimmerBox(
      width: width,
      height: height,
      borderRadius: borderRadius ?? AppDimensions.borderRadiusMd,
    );
  }
}
