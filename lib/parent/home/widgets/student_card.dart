import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

final _money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

class PremiumStudentCard extends StatelessWidget {
  const PremiumStudentCard({
    super.key,
    required this.data,
    required this.student,
    required this.onPayPressed,
  });

  final ParentReady data;
  final Student student;
  final VoidCallback onPayPressed;

  void _showChildPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose child',
                style: TextStyleHelper.instance.body14BoldPlusJakartaSans,
              ),
              const SizedBox(height: 10),
              ...data.data.students.indexed.map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: entry.$1 == data.selectedStudent
                        ? AppColors.primary
                        : const Color(0xFFF1F1F3),
                    child: Text(
                      entry.$2.name.characters.first,
                      style: TextStyle(
                        color: entry.$1 == data.selectedStudent
                            ? Colors.white
                            : AppColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    entry.$2.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(entry.$2.className),
                  trailing: entry.$1 == data.selectedStudent
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () {
                    context.read<ParentBloc>().add(StudentSelected(entry.$1));
                    Navigator.pop(sheetContext);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF19191D), Color(0xFF3D1014), Color(0xFF8B0B13)],
            stops: [0, .62, 1],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33260003),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -42,
              top: -58,
              child: GlowOrb(size: 170, color: Color(0x33FF535A)),
            ),
            Positioned(
              left: -52,
              bottom: -92,
              child: GlowOrb(size: 190, color: Color(0x1AFFFFFF)),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showChildPicker(context),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .13),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              student.name.characters.first,
                              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: AppColors.primary),
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyleHelper.instance.body14BoldPlusJakartaSans.copyWith(color: Colors.white),
                                ),
                                Text(
                                  '${student.className} · Roll ${student.roll}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white60),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A36A),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'ACTIVE',
                              style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: Colors.white, letterSpacing: .7),
                            ),
                          ),
                          const Icon(Icons.expand_more, color: Colors.white70),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'OUTSTANDING BALANCE',
                              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Colors.white54, letterSpacing: 1.1),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _money.format(student.balance),
                              style: TextStyleHelper.instance.title22BlackPlusJakartaSans.copyWith(color: Colors.white, height: 1.1, letterSpacing: -.6),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: onPayPressed,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.ink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          'Pay now',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 17),
                  Divider(
                    color: Colors.white.withValues(alpha: .14),
                    height: 1,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: HeroMetric(
                          icon: Icons.fact_check_outlined,
                          label: 'Attendance',
                          value: '91.3%',
                        ),
                      ),
                      HeroDivider(),
                      Expanded(
                        child: HeroMetric(
                          icon: Icons.workspace_premium_outlined,
                          label: 'Grade',
                          value: 'A+',
                        ),
                      ),
                      HeroDivider(),
                      Expanded(
                        child: HeroMetric(
                          icon: Icons.leaderboard_outlined,
                          label: 'Class rank',
                          value: '#3',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class GlowOrb extends StatelessWidget {
  const GlowOrb({super.key, required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class HeroMetric extends StatelessWidget {
  const HeroMetric({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white60, size: 14),
              const SizedBox(width: 5),
              Text(
                value,
                style: TextStyleHelper.instance.body14BoldPlusJakartaSans.copyWith(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white54),
          ),
        ],
      );
}

class HeroDivider extends StatelessWidget {
  const HeroDivider({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 28,
        color: Colors.white12,
      );
}
