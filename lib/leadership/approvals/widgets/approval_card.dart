import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:orison_parent_app/leadership/core/models/leadership_models.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

final _money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

class ApprovalCard extends StatelessWidget {
  const ApprovalCard({
    super.key,
    required this.item,
    required this.onReviewPressed,
    required this.onRequestChangesPressed,
    required this.onRejectPressed,
    required this.onApprovePressed,
  });

  final LeadershipApproval item;
  final VoidCallback onReviewPressed;
  final VoidCallback onRequestChangesPressed;
  final VoidCallback onRejectPressed;
  final VoidCallback onApprovePressed;

  @override
  Widget build(BuildContext context) {
    final pending = item.status == 'Pending';
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ApprovalPill(text: item.type, color: AppColors.royal),
              const SizedBox(width: 6),
              ApprovalPill(
                text: '${item.risk} risk',
                color: item.risk == 'Critical' || item.risk == 'High'
                    ? AppColors.primary
                    : const Color(0xFFE89718),
              ),
              const Spacer(),
              Text(
                item.timeLabel,
                style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            item.title,
            style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: AppColors.muted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  item.submittedBy,
                  style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: AppColors.muted),
                ),
              ),
              if (item.amount != null)
                Text(
                  _money.format(item.amount),
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans,
                ),
            ],
          ),
          const SizedBox(height: 9),
          InkWell(
            onTap: onReviewPressed,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.fact_check_outlined, size: 17, color: AppColors.royal),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Review context, impact and evidence',
                      style: TextStyleHelper.instance.body11RegularPlusJakartaSans,
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.muted),
                ],
              ),
            ),
          ),
          if (pending) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onRequestChangesPressed,
                icon: const Icon(Icons.rate_review_outlined, size: 17),
                label: Text('Request clarification or changes'),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onRejectPressed,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text('Reject'),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onApprovePressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                    ),
                    icon: const Icon(Icons.done_rounded, size: 18),
                    label: Text('Approve'),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 12),
            ApprovalPill(
              text: item.status,
              color: item.status == 'Approved'
                  ? AppColors.green
                  : AppColors.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class ApprovalPill extends StatelessWidget {
  const ApprovalPill({super.key, required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: color),
        ),
      );
}
