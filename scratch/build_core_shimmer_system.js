const fs = require('fs');
const path = require('path');

const root = 'C:\\myprojects\\Mobile-App';
const shimmerDir = path.join(root, 'lib', 'core', 'shimmer');
if (!fs.existsSync(shimmerDir)) {
  fs.mkdirSync(shimmerDir, { recursive: true });
}

// 1. shimmer_theme.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_theme.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

/// Centralized configuration for shimmer loading animations.
abstract final class ShimmerTheme {
  ShimmerTheme._();

  /// Consistent global animation speed (1400 ms)
  static const Duration duration = Duration(milliseconds: 1400);

  /// Light theme base color
  static const Color baseColor = Color(0xFFE2E8F0);

  /// Light theme highlight color
  static const Color highlightColor = Color(0xFFF8FAFC);

  /// Dark theme base color
  static const Color darkBaseColor = Color(0xFF1E293B);

  /// Dark theme highlight color
  static const Color darkHighlightColor = Color(0xFF334155);

  /// Helper to get appropriate base color based on brightness
  static Color getBaseColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkBaseColor : baseColor;
  }

  /// Helper to get appropriate highlight color based on brightness
  static Color getHighlightColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? darkHighlightColor : highlightColor;
  }
}
`);

// 2. app_shimmer.dart
fs.writeFileSync(path.join(shimmerDir, 'app_shimmer.dart'), `import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'shimmer_theme.dart';

/// Global wrapper that adds animated shimmer effect to child placeholders.
class AppShimmer extends StatelessWidget {
  const AppShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Shimmer.fromColors(
        baseColor: baseColor ?? ShimmerTheme.getBaseColor(context),
        highlightColor: highlightColor ?? ShimmerTheme.getHighlightColor(context),
        period: duration ?? ShimmerTheme.duration,
        child: child,
      ),
    );
  }
}
`);

// 3. shimmer_box.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_box.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

/// Basic rectangular shimmer placeholder with customizable dimensions and border radius.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius,
    this.color,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: borderRadius ?? AppDimensions.borderRadiusMd,
      ),
    );
  }
}
`);

// 4. shimmer_circle.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_circle.dart'), `import 'package:flutter/material.dart';

/// Circular shimmer placeholder for avatars, icons, and status dots.
class ShimmerCircle extends StatelessWidget {
  const ShimmerCircle({
    super.key,
    required this.size,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color ?? Colors.white,
      ),
    );
  }
}
`);

// 5. shimmer_text.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_text.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

/// Shimmer placeholder specifically shaped like a line of text.
class ShimmerText extends StatelessWidget {
  const ShimmerText({
    super.key,
    this.width = 100.0,
    this.height = 14.0,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? AppDimensions.borderRadiusXs,
      ),
    );
  }
}
`);

// 6. shimmer_card.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_card.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';

/// Shimmer card wrapper for container-level skeletons.
class ShimmerCard extends StatelessWidget {
  const ShimmerCard({
    super.key,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius,
    this.child,
  });

  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? AppDimensions.paddingCard,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius ?? AppDimensions.radiusXl),
      ),
      child: child,
    );
  }
}
`);

// 7. shimmer_list_tile.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_list_tile.dart'), `import 'package:flutter/material.dart';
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
`);

// 8. shimmer_stat_card.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_stat_card.dart'), `import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/app_dimensions.dart';
import 'shimmer_box.dart';
import 'shimmer_circle.dart';
import 'shimmer_text.dart';

/// Stat/Metric card shimmer skeleton for dashboard KPI grids.
class ShimmerStatCard extends StatelessWidget {
  const ShimmerStatCard({
    super.key,
    this.height = 96.0,
    this.hasIcon = true,
  });

  final double height;
  final bool hasIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: AppDimensions.paddingCardSm,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDimensions.borderRadiusXl,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (hasIcon) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const ShimmerCircle(size: 24),
                ShimmerBox(width: 40, height: 12, borderRadius: AppDimensions.borderRadiusSm),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSm),
          ],
          const ShimmerText(width: 60, height: 18),
          const SizedBox(height: AppDimensions.spacingXxs),
          const ShimmerText(width: 80, height: 11),
        ],
      ),
    );
  }
}
`);

// 9. shimmer_section.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_section.dart'), `import 'package:flutter/material.dart';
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
`);

// 10. shimmer_button.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_button.dart'), `import 'package:flutter/material.dart';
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
`);

// 11. shimmer_input.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_input.dart'), `import 'package:flutter/material.dart';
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
`);

// 12. shimmer_avatar.dart
fs.writeFileSync(path.join(shimmerDir, 'shimmer_avatar.dart'), `import 'package:flutter/material.dart';
import 'shimmer_circle.dart';

/// Avatar shimmer skeleton matching standard profile sizes (small: 36, medium: 48, large: 64).
class ShimmerAvatar extends StatelessWidget {
  const ShimmerAvatar.small({super.key}) : size = 36.0;
  const ShimmerAvatar.medium({super.key}) : size = 48.0;
  const ShimmerAvatar.large({super.key}) : size = 64.0;
  const ShimmerAvatar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ShimmerCircle(size: size);
  }
}
`);

// 13. shimmer.dart barrel export
fs.writeFileSync(path.join(shimmerDir, 'shimmer.dart'), `export 'app_shimmer.dart';
export 'shimmer_theme.dart';
export 'shimmer_box.dart';
export 'shimmer_circle.dart';
export 'shimmer_text.dart';
export 'shimmer_card.dart';
export 'shimmer_list_tile.dart';
export 'shimmer_stat_card.dart';
export 'shimmer_section.dart';
export 'shimmer_button.dart';
export 'shimmer_input.dart';
export 'shimmer_avatar.dart';
`);

console.log('Core shimmer system created successfully!');
