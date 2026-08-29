import 'package:flutter/material.dart';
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
