import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

/// Shimmer card wrapper for container-level skeletons.
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({
    super.key,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = 16.0,
    this.child,
  });

  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final dynamic borderRadius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    BorderRadius effectiveBorderRadius;
    if (borderRadius is BorderRadius) {
      effectiveBorderRadius = borderRadius as BorderRadius;
    } else if (borderRadius is num) {
      effectiveBorderRadius =
          BorderRadius.circular((borderRadius as num).toDouble());
    } else {
      effectiveBorderRadius =
          BorderRadius.circular(AppDimensions.radiusXl);
    }

    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? AppDimensions.paddingCard,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: effectiveBorderRadius,
      ),
      child: child,
    );
  }
}
