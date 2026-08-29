import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/core/theme/app_colors.dart';

final _money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final _shortDate = DateFormat('dd MMM yyyy');

class FeeSummaryHero extends StatelessWidget {
  const FeeSummaryHero({
    super.key,
    required this.totalDue,
    required this.previousYearDue,
    required this.paidThisYear,
  });

  final double totalDue;
  final double previousYearDue;
  final double paidThisYear;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF21172F), Color(0xFF622250), Color(0xFFC8343F)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6B263F).withValues(alpha: .22),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'TOTAL OUTSTANDING',
                    style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white70, letterSpacing: 1),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Marcus',
                    style: TextStyleHelper.instance.title22BlackPlusJakartaSans.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _money.format(totalDue),
              style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white, height: 1),
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Expanded(
                  child: FeeHeroMetric(
                    label: 'Previous year due',
                    value: _money.format(previousYearDue),
                    alert: previousYearDue > 0,
                  ),
                ),
                Container(width: 1, height: 34, color: Colors.white24),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: FeeHeroMetric(
                      label: 'Paid this year',
                      value: _money.format(paidThisYear),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class FeeHeroMetric extends StatelessWidget {
  const FeeHeroMetric({
    super.key,
    required this.label,
    required this.value,
    this.alert = false,
  });

  final String label;
  final String value;
  final bool alert;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white54)),
          const SizedBox(height: 3),
          Row(
            children: [
              if (alert) ...[
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFFFC766),
                  size: 15,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  value,
                  style: TextStyleHelper.instance.body14BoldPlusJakartaSans.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      );
}

class FeeItemCard extends StatelessWidget {
  const FeeItemCard({
    super.key,
    required this.fee,
    required this.onPay,
    this.onViewReceipt,
    this.onDownloadReceipt,
  });

  final FeeItem fee;
  final VoidCallback onPay;
  final VoidCallback? onViewReceipt;
  final VoidCallback? onDownloadReceipt;

  @override
  Widget build(BuildContext context) {
    final paid = fee.balance <= 0;
    final overdue = fee.status == 'Overdue';
    final color = paid
        ? const Color(0xFF07966C)
        : overdue
            ? const Color(0xFFD14A45)
            : const Color(0xFFDA8510);
    final progress = fee.amount == 0 ? 0.0 : fee.paidAmount / fee.amount;
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8E7EC)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .025),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  paid ? Icons.verified_rounded : Icons.receipt_long_rounded,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fee.title,
                      style: TextStyleHelper.instance.body14BlackPlusJakartaSans,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Due ${_shortDate.format(fee.dueDate)}',
                      style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  fee.status,
                  style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 6,
              backgroundColor: const Color(0xFFEEEFF3),
              valueColor: AlwaysStoppedAnimation<Color>(
                paid ? const Color(0xFF07966C) : const Color(0xFF4664D4),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              FeeAmountLabel(label: 'Total', amount: fee.amount),
              const SizedBox(width: 18),
              FeeAmountLabel(label: 'Paid', amount: fee.paidAmount),
              const Spacer(),
              FeeAmountLabel(
                label: 'Balance',
                amount: fee.balance,
                strong: true,
              ),
            ],
          ),
          if (fee.transactionId != null) ...[
            const SizedBox(height: 9),
            Text(
              'Transaction ID  ${fee.transactionId}',
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 11),
            const Divider(height: 1),
            const SizedBox(height: 11),
            Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: Color(0xFF07966C),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment receipt',
                        style: TextStyleHelper.instance.body14BoldPlusJakartaSans,
                      ),
                      Text(
                        'Verified and ready to download',
                        style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                if (onViewReceipt != null)
                  TextButton.icon(
                    onPressed: onViewReceipt,
                    icon: const Icon(Icons.visibility_outlined, size: 17),
                    label: Text('View'),
                  ),
                if (onDownloadReceipt != null)
                  IconButton(
                    tooltip: 'Download receipt PDF',
                    onPressed: onDownloadReceipt,
                    icon: const Icon(
                      Icons.download_rounded,
                      color: Color(0xFF3157C8),
                    ),
                  ),
              ],
            ),
          ],
          if (!paid) ...[
            const SizedBox(height: 13),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onPay,
                icon: const Icon(Icons.qr_code_2_rounded, size: 19),
                label: Text('Pay now'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class FeeAmountLabel extends StatelessWidget {
  const FeeAmountLabel({
    super.key,
    required this.label,
    required this.amount,
    this.strong = false,
  });

  final String label;
  final double amount;
  final bool strong;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 2),
          Text(
            _money.format(amount),
            style: TextStyle(
              color: strong ? const Color(0xFF1E293B) : const Color(0xFF64748B),
              fontSize: strong ? 13 : 11,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ],
      );
}
