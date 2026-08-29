import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/brand_config.dart';

const navy = AppColors.navy;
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
const teacherBlue = AppColors.teacherAccent;
final dateFormat = DateFormat('dd MMM yyyy');

void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class PillWidget extends StatelessWidget {
  const PillWidget({required this.text, required this.color, super.key});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: .3)),
        ),
        child: Text(
          text,
          style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: color),
        ),
      );
}

class PageIntroWidget extends StatelessWidget {
  const PageIntroWidget({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border),
        ),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: royal.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: royal, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                badge,
                style: TextStyleHelper.instance.body9_5BlackPlusJakartaSans.copyWith(color: royal, letterSpacing: .7),
              ),
              const SizedBox(height: 3),
              Text(title,
                  style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: muted)),
            ]),
          ),
        ]),
      );
}

class StatusPillWidget extends StatelessWidget {
  const StatusPillWidget({required this.label, required this.color, super.key});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),
        ),
      );
}

class WorkflowHeroWidget extends StatelessWidget {
  const WorkflowHeroWidget({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.accentColor,
    super.key,
  });

  final String title;
  final String subtitle;
  final String tag;
  final Color accentColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2E7F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tag,
                  style: TextStyleHelper.instance.body10_5BoldPlusJakartaSans.copyWith(color: accentColor),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyleHelper.instance.body13BoldPlusJakartaSans.copyWith(color: Color(0xFF1B2337)),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF6B778D)),
            ),
          ],
        ),
      );
}

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: const Color(0xFF6B778D)),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyleHelper.instance.body13BoldPlusJakartaSans.copyWith(color: Color(0xFF1B2337)),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF6B778D)),
              ),
            ],
          ),
        ),
      );
}
