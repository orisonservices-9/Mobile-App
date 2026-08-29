import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/brand_config.dart';

class SchoolLogo extends StatelessWidget {
  const SchoolLogo({
    super.key,
    required this.size,
    this.badgeColor = AppColors.primary,
  });

  final double size;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: badgeColor,
        shape: BoxShape.circle,
        boxShadow: AppShadows.hero,
        border: Border.all(
          color: AppColors.white.withValues(alpha: .2),
          width: 2,
        ),
      ),
      child: Icon(
        Icons.school_rounded,
        color: AppColors.textInverse,
        size: size * .51,
      ),
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const SchoolLogo(size: 72),
          const SizedBox(height: AppDimensions.spacingLg),
          Text(
            SchoolBrand.schoolName,
            textAlign: TextAlign.center,
            style: TextStyleHelper.instance.heading24BlackPlusJakartaSans.copyWith(
              color: AppColors.textInverse,
              letterSpacing: -.4,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'One school. One secure app.',
            style: TextStyleHelper.instance.body11MediumPlusJakartaSans.copyWith(
              color: const Color(0xCCFFFFFF),
            ),
          ),
        ],
      );
}
