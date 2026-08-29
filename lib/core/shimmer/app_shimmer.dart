import 'package:flutter/material.dart';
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
