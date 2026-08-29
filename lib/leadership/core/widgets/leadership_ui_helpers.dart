import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/brand_config.dart';

const midnight = AppColors.midnight;
const royal = AppColors.royal;
const softBlue = Color(0xFF4C7FD4);
const bg = AppColors.background;
const surface = AppColors.surface;
const card = AppColors.card;
const textDark = AppColors.textPrimary;
const muted = AppColors.textMuted;
const border = AppColors.border;
const green = AppColors.success;
const amber = AppColors.warning;
const red = AppColors.primary;

final money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class PillWidget extends StatelessWidget {
  const PillWidget({required this.text, required this.color, super.key});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingSm,
          vertical: AppDimensions.spacingXxs,
        ),
        decoration: AppDecorations.statusPill(color),
        child: Text(text,
            style: TextStyleHelper.instance.body9_5ExtraBoldPlusJakartaSans.copyWith(color: color)),
      );
}

class SectionHeadingWidget extends StatelessWidget {
  const SectionHeadingWidget({required this.title, required this.subtitle, super.key});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: AppTextStyles.titleMedium.copyWith(
              fontSize: AppFontSizes.subhead,
              fontWeight: AppFontWeights.black,
            )),
        const SizedBox(height: 2),
        Text(subtitle,
            style: AppTextStyles.caption.copyWith(
              fontSize: AppFontSizes.xs,
              color: muted,
            )),
      ]);
}
