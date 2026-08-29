import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';
import 'shimmer_circle.dart';
import 'shimmer_text.dart';

/// Reusable list item shimmer skeleton with leading avatar, title, subtitle, and trailing element.
class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({
    super.key,
    this.leadingSize = 44.0,
    this.titleWidth = 140.0,
    this.subtitleWidth = 90.0,
    this.trailingWidth = 50.0,
    this.padding,
  });

  final double leadingSize;
  final double titleWidth;
  final double subtitleWidth;
  final double trailingWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: AppDimensions.spacingSm),
      child: Row(
        children: [
          ShimmerCircle(size: leadingSize),
          const SizedBox(width: AppDimensions.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShimmerText(width: titleWidth, height: 14),
                const SizedBox(height: AppDimensions.spacingXs),
                ShimmerText(width: subtitleWidth, height: 11),
              ],
            ),
          ),
          if (trailingWidth > 0) ...[
            const SizedBox(width: AppDimensions.spacingMd),
            ShimmerText(width: trailingWidth, height: 12),
          ],
        ],
      ),
    );
  }
}
