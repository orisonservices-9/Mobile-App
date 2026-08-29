import 'package:orison_parent_app/parent/fees/widgets/fees_shimmer.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/parent/parent_all_pages.dart';
import 'package:orison_parent_app/shared/widgets/parent_module_page.dart';

const orisonRed = AppColors.primary;
const ink = AppColors.ink;
const canvas = AppColors.canvas;
const _muted = AppColors.muted;

final money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final shortDate = DateFormat('dd MMM yyyy');

class FeesPage extends StatelessWidget {
  const FeesPage({super.key});

  void _openPayment(BuildContext context, FeeItem fee) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FeePaymentSheet(fee: fee),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {
        if (state is! ParentReady) {
          return const FeesShimmer();
        }
        final s = state;
        final due =
            s.data.fees.fold<double>(0, (sum, item) => sum + item.balance);
        final previousFees =
            s.data.fees.where((fee) => fee.academicYear == '2025–26').toList();
        final currentFees =
            s.data.fees.where((fee) => fee.academicYear == '2026–27').toList();
        final overdue =
            previousFees.fold<double>(0, (sum, fee) => sum + fee.balance);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text('Fees & payments',
                style: TextStyleHelper.instance.title22ExtraBoldPlusJakartaSans),
            const SizedBox(height: 4),
            Text('Academic year-wise fee details for Marcus',
                style: TextStyleHelper.instance.body13RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
            const SizedBox(height: 16),
            _FeeSummaryHero(
              totalDue: due,
              previousYearDue: overdue,
              paidThisYear: currentFees.fold<double>(
                  0, (sum, fee) => sum + fee.paidAmount),
            ),
            const SizedBox(height: 24),
            _AcademicYearFeeSection(
              year: '2025–26',
              label: 'Previous academic year',
              fees: previousFees,
              isPreviousYear: true,
              onPay: (fee) => _openPayment(context, fee),
            ),
            const SizedBox(height: 22),
            _AcademicYearFeeSection(
              year: '2026–27',
              label: 'Present academic year',
              fees: currentFees,
              onPay: (fee) => _openPayment(context, fee),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined,
                      color: Color(0xFF475569), size: 20),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Payments are updated only after the transaction ID and attached proof are verified against the school account.',
                      style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      });
}

class _FeeSummaryHero extends StatelessWidget {
  const _FeeSummaryHero({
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.account_balance_wallet_rounded,
                  color: Colors.white, size: 23),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text('TOTAL OUTSTANDING',
                  style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans.copyWith(color: Colors.white70, letterSpacing: 1)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Marcus',
                  style: TextStyleHelper.instance.body10BoldPlusJakartaSans.copyWith(color: Colors.white)),
            ),
          ]),
          const SizedBox(height: 16),
          Text(money.format(totalDue),
              style: TextStyleHelper.instance.display34BlackPlusJakartaSans.copyWith(color: Colors.white, height: 1)),
          const SizedBox(height: 17),
          Row(children: [
            Expanded(
              child: _FeeHeroMetric(
                label: 'Previous year due',
                value: money.format(previousYearDue),
                alert: previousYearDue > 0,
              ),
            ),
            Container(width: 1, height: 34, color: Colors.white24),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: _FeeHeroMetric(
                  label: 'Paid this year',
                  value: money.format(paidThisYear),
                ),
              ),
            ),
          ]),
        ]),
      );
}

class _FeeHeroMetric extends StatelessWidget {
  const _FeeHeroMetric({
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
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white54)),
          const SizedBox(height: 3),
          Row(children: [
            if (alert) ...[
              const Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFFFC766), size: 15),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(value,
                  style: TextStyleHelper.instance.body14ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
            ),
          ]),
        ],
      );
}

class _AcademicYearFeeSection extends StatelessWidget {
  const _AcademicYearFeeSection({
    required this.year,
    required this.label,
    required this.fees,
    required this.onPay,
    this.isPreviousYear = false,
  });
  final String year;
  final String label;
  final List<FeeItem> fees;
  final ValueChanged<FeeItem> onPay;
  final bool isPreviousYear;

  @override
  Widget build(BuildContext context) {
    final due = fees.fold<double>(0, (sum, fee) => sum + fee.balance);
    final accent =
        isPreviousYear ? const Color(0xFFD14A45) : const Color(0xFF3157C8);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 5,
          height: 38,
          decoration: BoxDecoration(
              color: accent, borderRadius: BorderRadius.circular(5)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style:
                    TextStyleHelper.instance.body16ExtraBoldPlusJakartaSans),
            Text('Academic year $year',
                style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: (due > 0 ? accent : const Color(0xFF07966C))
                .withValues(alpha: .1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(due > 0 ? '${money.format(due)} due' : 'Fully paid',
              style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: due > 0 ? accent : const Color(0xFF07966C))),
        ),
      ]),
      const SizedBox(height: 12),
      ...fees.map((fee) => _FeeItemCard(fee: fee, onPay: () => onPay(fee))),
    ]);
  }
}

class _FeeItemCard extends StatelessWidget {
  const _FeeItemCard({required this.fee, required this.onPay});
  final FeeItem fee;
  final VoidCallback onPay;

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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
                paid ? Icons.verified_rounded : Icons.receipt_long_rounded,
                color: color,
                size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(fee.title,
                  style: TextStyleHelper.instance.body14ExtraBoldPlusJakartaSans),
              const SizedBox(height: 3),
              Text('Due ${shortDate.format(fee.dueDate)}',
                  style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(fee.status,
                style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: color)),
          ),
        ]),
        const SizedBox(height: 15),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: progress.clamp(0, 1),
            minHeight: 6,
            backgroundColor: const Color(0xFFEEEFF3),
            valueColor: AlwaysStoppedAnimation<Color>(
                paid ? const Color(0xFF07966C) : const Color(0xFF4664D4)),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          _FeeAmountLabel(label: 'Total', amount: fee.amount),
          const SizedBox(width: 18),
          _FeeAmountLabel(label: 'Paid', amount: fee.paidAmount),
          const Spacer(),
          _FeeAmountLabel(label: 'Balance', amount: fee.balance, strong: true),
        ]),
        if (fee.transactionId != null) ...[
          const SizedBox(height: 9),
          Text('Transaction ID  ${fee.transactionId}',
              style: TextStyleHelper.instance.body10SemiBoldPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          const SizedBox(height: 11),
          const Divider(height: 1),
          const SizedBox(height: 11),
          Row(children: [
            const Icon(Icons.receipt_long_rounded,
                color: Color(0xFF07966C), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payment receipt',
                        style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans),
                    Text('Verified and ready to download',
                        style:
                            TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                  ]),
            ),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => _FeeReceiptPage(fee: fee)),
              ),
              icon: const Icon(Icons.visibility_outlined, size: 17),
              label: Text('View'),
            ),
            IconButton(
              tooltip: 'Download receipt PDF',
              onPressed: () => _downloadFeeReceipt(context, fee),
              icon:
                  const Icon(Icons.download_rounded, color: Color(0xFF3157C8)),
            ),
          ]),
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
      ]),
    );
  }
}

class _FeeAmountLabel extends StatelessWidget {
  const _FeeAmountLabel({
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
          Text(label,
              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8))),
          const SizedBox(height: 2),
          Text(money.format(amount),
              style: TextStyle(
                  color: strong
                      ? const Color(0xFF1E293B)
                      : const Color(0xFF64748B),
                  fontSize: strong ? 13 : 11,
                  fontWeight: strong ? FontWeight.w900 : FontWeight.w700)),
        ],
      );
}

String _feeReceiptNumber(FeeItem fee) {
  final transaction = fee.transactionId ?? fee.id;
  final suffix = transaction.length > 6
      ? transaction.substring(transaction.length - 6)
      : transaction;
  return 'OR-${fee.academicYear.replaceAll('–', '')}-$suffix';
}

Future<Uint8List> _buildFeeReceiptPdf(FeeItem fee) async {
  final document = pw.Document(
    title: 'Orison payment receipt ${_feeReceiptNumber(fee)}',
    author: 'Orison International School',
  );
  final receiptDate = fee.paidOn ?? fee.dueDate;
  final amount = fee.receiptAmount ?? fee.paidAmount;
  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(42),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(22),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#23172E'),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Row(children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('ORISON INTERNATIONAL SCHOOL',
                        style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 17,
                            fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text('Official fee payment receipt',
                        style: const pw.TextStyle(
                            color: PdfColors.grey300, fontSize: 10)),
                  ],
                ),
              ),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#0A8F69'),
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Text('PAID',
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold)),
              ),
            ]),
          ),
          pw.SizedBox(height: 28),
          pw.Text('PAYMENT RECEIPT',
              style: pw.TextStyle(
                  color: PdfColor.fromHex('#C91425'),
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1.2)),
          pw.SizedBox(height: 6),
          pw.Text(_feeReceiptNumber(fee),
              style:
                  pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 24),
          _pdfReceiptRow('Student', 'Marcus Thorne'),
          _pdfReceiptRow('Admission number', 'EP-2024-0812'),
          _pdfReceiptRow('Academic year', fee.academicYear),
          _pdfReceiptRow('Fee description', fee.title),
          _pdfReceiptRow('Payment date', shortDate.format(receiptDate)),
          _pdfReceiptRow('Transaction ID / UTR', fee.transactionId ?? '—'),
          pw.Divider(height: 34, color: PdfColors.grey300),
          pw.Row(children: [
            pw.Expanded(
              child: pw.Text('Amount received',
                  style: const pw.TextStyle(
                      color: PdfColors.grey700, fontSize: 13)),
            ),
            pw.Text('INR ${amount.toStringAsFixed(0)}',
                style: pw.TextStyle(
                    color: PdfColor.fromHex('#0A8F69'),
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold)),
          ]),
          pw.Spacer(),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Text(
              'This is a system-generated receipt verified against the school payment record. No signature is required.',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 9),
            ),
          ),
        ],
      ),
    ),
  );
  return document.save();
}

pw.Widget _pdfReceiptRow(String label, String value) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      child: pw.Row(children: [
        pw.SizedBox(
          width: 150,
          child: pw.Text(label,
              style:
                  const pw.TextStyle(color: PdfColors.grey600, fontSize: 11)),
        ),
        pw.Expanded(
          child: pw.Text(value,
              style:
                  pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ),
      ]),
    );

Future<void> _downloadFeeReceipt(BuildContext context, FeeItem fee) async {
  try {
    await Printing.sharePdf(
      bytes: await _buildFeeReceiptPdf(fee),
      filename: '${_feeReceiptNumber(fee)}.pdf',
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to prepare the receipt PDF.')),
      );
    }
  }
}

class _FeeReceiptPage extends StatelessWidget {
  const _FeeReceiptPage({required this.fee});
  final FeeItem fee;

  @override
  Widget build(BuildContext context) {
    final receiptDate = fee.paidOn ?? fee.dueDate;
    final amount = fee.receiptAmount ?? fee.paidAmount;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(title: Text('Payment receipt')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE6E5EA)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .06),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF21172F), Color(0xFF6C264D)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: Colors.white12,
                    child: Icon(Icons.school_rounded, color: Colors.white),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ORISON INTERNATIONAL SCHOOL',
                              style: TextStyleHelper.instance.body12BlackPlusJakartaSans.copyWith(color: Colors.white, letterSpacing: .4)),
                          SizedBox(height: 3),
                          Text('Official fee payment receipt',
                              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white60)),
                        ]),
                  ),
                  Icon(Icons.verified_rounded, color: Color(0xFF69E6BC)),
                ]),
              ),
              const SizedBox(height: 22),
              Text('PAYMENT SUCCESSFUL',
                  style: TextStyleHelper.instance.body10BlackPlusJakartaSans.copyWith(color: Color(0xFF07966C), letterSpacing: 1.1)),
              const SizedBox(height: 7),
              Text(money.format(amount),
                  style: TextStyleHelper.instance.display34BlackPlusJakartaSans),
              const SizedBox(height: 5),
              Text(_feeReceiptNumber(fee),
                  style:
                      TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              const SizedBox(height: 22),
              const Divider(height: 1),
              const SizedBox(height: 12),
              _ReceiptDetailRow(label: 'Student', value: 'Marcus Thorne'),
              _ReceiptDetailRow(label: 'Admission no.', value: 'EP-2024-0812'),
              _ReceiptDetailRow(
                  label: 'Academic year', value: fee.academicYear),
              _ReceiptDetailRow(label: 'Fee', value: fee.title),
              _ReceiptDetailRow(
                  label: 'Payment date', value: shortDate.format(receiptDate)),
              _ReceiptDetailRow(
                  label: 'Transaction ID', value: fee.transactionId ?? '—'),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF8F2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  Icon(Icons.verified_user_rounded,
                      color: Color(0xFF07966C), size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Verified against the school payment record',
                        style: TextStyleHelper.instance.body10BoldPlusJakartaSans.copyWith(color: Color(0xFF087D68))),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () => _downloadFeeReceipt(context, fee),
              icon: const Icon(Icons.download_rounded),
              label: Text('Download receipt PDF'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptDetailRow extends StatelessWidget {
  const _ReceiptDetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 102,
            child: Text(label,
                style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8))),
          ),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                style:
                    TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
          ),
        ]),
      );
}

class _FeePaymentSheet extends StatefulWidget {
  const _FeePaymentSheet({required this.fee});
  final FeeItem fee;

  @override
  State<_FeePaymentSheet> createState() => _FeePaymentSheetState();
}

class _FeePaymentSheetState extends State<_FeePaymentSheet> {
  late final TextEditingController _amountController;
  final _transactionController = TextEditingController();
  final _picker = ImagePicker();
  bool _payFull = true;
  XFile? _proof;

  double get _selectedAmount => _payFull
      ? widget.fee.balance
      : double.tryParse(_amountController.text.trim()) ?? 0;

  String get _qrData =>
      'upi://pay?pa=orisonschool@upi&pn=Orison%20International%20School&am=${_selectedAmount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(widget.fee.title)}';

  @override
  void initState() {
    super.initState();
    _amountController =
        TextEditingController(text: widget.fee.balance.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _transactionController.dispose();
    super.dispose();
  }

  Future<void> _pickProof(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 82);
    if (picked != null && mounted) setState(() => _proof = picked);
  }

  void _submit() {
    final amount = _selectedAmount;
    if (amount <= 0 || amount > widget.fee.balance) {
      _showError('Enter an amount up to ${money.format(widget.fee.balance)}.');
      return;
    }
    if (_transactionController.text.trim().length < 8) {
      _showError('Enter a valid transaction ID with at least 8 characters.');
      return;
    }
    if (_proof == null) {
      _showError('Attach a screenshot or photo of the payment proof.');
      return;
    }
    context.read<ParentBloc>().add(FeePaymentProofSubmitted(
          feeId: widget.fee.id,
          amount: amount,
          transactionId: _transactionController.text.trim().toUpperCase(),
          proofName: _proof!.name,
        ));
    Navigator.pop(context);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Container(
        height: MediaQuery.sizeOf(context).height * .93,
        decoration: const BoxDecoration(
          color: Color(0xFFF8F8FA),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD5D5DB),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
            child: Row(children: [
              Expanded(
                child: Text('Pay school fee',
                    style:
                        TextStyleHelper.instance.title21BlackPlusJakartaSans),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  18, 4, 18, 24 + MediaQuery.viewInsetsOf(context).bottom),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE8E7EC)),
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFECEC),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(Icons.receipt_long_rounded,
                              color: orisonRed),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.fee.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                Text('Academic year ${widget.fee.academicYear}',
                                    style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                              ]),
                        ),
                        Text(money.format(widget.fee.balance),
                            style: TextStyleHelper.instance.body16BlackPlusJakartaSans),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    const _PaymentStepLabel(
                        number: '1', title: 'Choose payment amount'),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: _AmountChoiceCard(
                          selected: _payFull,
                          title: 'Pay full amount',
                          value: money.format(widget.fee.balance),
                          onTap: () => setState(() => _payFull = true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _AmountChoiceCard(
                          selected: !_payFull,
                          title: 'Custom amount',
                          value: 'Enter manually',
                          onTap: () => setState(() => _payFull = false),
                        ),
                      ),
                    ]),
                    if (!_payFull) ...[
                      const SizedBox(height: 11),
                      TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Amount to pay',
                          prefixText: '₹  ',
                          prefixIcon: Icon(Icons.currency_rupee_rounded),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    const _PaymentStepLabel(
                        number: '2', title: 'Scan the school QR and pay'),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171526),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: QrImageView(
                            data: _qrData,
                            size: 164,
                            eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Color(0xFF171526)),
                            dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Color(0xFF171526)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('ORISON INTERNATIONAL SCHOOL',
                            style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans.copyWith(color: Colors.white, letterSpacing: .5)),
                        const SizedBox(height: 3),
                        Text(
                            'Scan using another mobile  •  ${money.format(_selectedAmount)}',
                            style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white60)),
                        const SizedBox(height: 3),
                        Text('UPI ID: orisonschool@upi',
                            style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFFFFC766))),
                      ]),
                    ),
                    const SizedBox(height: 22),
                    const _PaymentStepLabel(
                        number: '3', title: 'Enter transaction details'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _transactionController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Transaction ID / UTR number',
                        hintText: 'Example: 628401927364',
                        prefixIcon: Icon(Icons.tag_rounded),
                      ),
                    ),
                    const SizedBox(height: 13),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _proof == null
                            ? Colors.white
                            : const Color(0xFFEAF8F2),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: _proof == null
                              ? const Color(0xFFD9D9E0)
                              : const Color(0xFF80CDB3),
                        ),
                      ),
                      child: Column(children: [
                        Row(children: [
                          Icon(
                            _proof == null
                                ? Icons.cloud_upload_outlined
                                : Icons.check_circle_rounded,
                            color: _proof == null
                                ? const Color(0xFF64748B)
                                : const Color(0xFF07966C),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _proof == null
                                        ? 'Attach payment proof here'
                                        : 'Payment proof attached',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    _proof?.name ??
                                        'Screenshot or clear photo of the receipt',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),
                                  ),
                                ]),
                          ),
                        ]),
                        const SizedBox(height: 11),
                        Row(children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickProof(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined,
                                  size: 18),
                              label: Text('Gallery'),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickProof(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined,
                                  size: 18),
                              label: Text('Camera'),
                            ),
                          ),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: Text('Submit payment for verification'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The fee status will update after the transaction details match the school payment record.',
                      textAlign: TextAlign.center,
                      style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8)),
                    ),
                  ]),
            ),
          ),
        ]),
      );
}

class _PaymentStepLabel extends StatelessWidget {
  const _PaymentStepLabel({required this.number, required this.title});
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) => Row(children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: const Color(0xFF24172D),
          child: Text(number,
              style: TextStyleHelper.instance.body10BlackPlusJakartaSans.copyWith(color: Colors.white)),
        ),
        const SizedBox(width: 8),
        Text(title,
            style: TextStyleHelper.instance.body14ExtraBoldPlusJakartaSans),
      ]);
}

class _AmountChoiceCard extends StatelessWidget {
  const _AmountChoiceCard({
    required this.selected,
    required this.title,
    required this.value,
    required this.onTap,
  });
  final bool selected;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFEFEF) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? orisonRed : const Color(0xFFE0E0E6),
              width: selected ? 1.5 : 1,
            ),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? orisonRed : const Color(0xFF94A3B8),
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(title,
                    style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
              ),
            ]),
            const SizedBox(height: 7),
            Text(value,
                style: TextStyleHelper.instance.body13BlackPlusJakartaSans.copyWith(color: selected ? orisonRed : const Color(0xFF64748B))),
          ]),
        ),
      );
}

