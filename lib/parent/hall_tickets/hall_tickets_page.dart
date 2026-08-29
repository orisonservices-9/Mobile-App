import 'package:orison_parent_app/parent/hall_tickets/widgets/hall_tickets_shimmer.dart';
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
import 'package:orison_parent_app/core/utils/brand_config.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/parent/parent_all_pages.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/shared/widgets/app_header.dart';
import 'package:orison_parent_app/shared/widgets/app_navbar.dart';
import 'package:orison_parent_app/shared/widgets/parent_module_page.dart';

const _orisonRed = AppColors.primary;
const orisonRed = AppColors.primary;
const _ink = AppColors.textPrimary;
const ink = AppColors.textPrimary;
const _canvas = AppColors.background;
const canvas = AppColors.background;
const _muted = AppColors.textMuted;

final _money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final money = _money;
final _shortDate = DateFormat('dd MMM yyyy');
final shortDate = _shortDate;

class _ParentModulePage extends StatelessWidget {
  const _ParentModulePage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: child,
      );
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

typedef HallTicketDetailPage = _HallTicketDetailPage;

const _unitTestThreeTicket = _HallTicketExam(
  title: 'Unit Test III',
  dates: '18 – 23 Sep 2026',
  venue: 'Senior Wing · Hall B',
  papers: [
    _HallTicketPaper('18 Sep', 'Mathematics', '9:00 – 10:30 AM'),
    _HallTicketPaper('19 Sep', 'English', '9:00 – 10:30 AM'),
    _HallTicketPaper('20 Sep', 'Science', '9:00 – 10:30 AM'),
    _HallTicketPaper('21 Sep', 'Social Studies', '9:00 – 10:30 AM'),
    _HallTicketPaper('22 Sep', 'Hindi', '9:00 – 10:30 AM'),
    _HallTicketPaper('23 Sep', 'Computer Science', '9:00 – 10:30 AM'),
  ],
);

const _termOneTicket = _HallTicketExam(
  title: 'Term I Examination',
  dates: '15 – 25 Jul 2026',
  venue: 'Senior Wing · Hall A',
  papers: [
    _HallTicketPaper('15 Jul', 'Mathematics', '9:00 – 11:00 AM'),
    _HallTicketPaper('17 Jul', 'English', '9:00 – 11:00 AM'),
    _HallTicketPaper('19 Jul', 'Science', '9:00 – 11:00 AM'),
    _HallTicketPaper('21 Jul', 'Social Studies', '9:00 – 11:00 AM'),
    _HallTicketPaper('23 Jul', 'Hindi', '9:00 – 11:00 AM'),
    _HallTicketPaper('25 Jul', 'Computer Science', '9:00 – 11:00 AM'),
  ],
);

const _unitTestTwoTicket = _HallTicketExam(
  title: 'Unit Test II',
  dates: '14 – 20 May 2026',
  venue: 'Senior Wing · Hall C',
  papers: [
    _HallTicketPaper('14 May', 'Mathematics', '9:00 – 10:30 AM'),
    _HallTicketPaper('15 May', 'Science', '9:00 – 10:30 AM'),
    _HallTicketPaper('16 May', 'English', '9:00 – 10:30 AM'),
    _HallTicketPaper('18 May', 'Hindi', '9:00 – 10:30 AM'),
    _HallTicketPaper('19 May', 'Social Studies', '9:00 – 10:30 AM'),
    _HallTicketPaper('20 May', 'Computer Science', '9:00 – 10:30 AM'),
  ],
);

class HallTicketsPage extends StatelessWidget {
  const HallTicketsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF6F8FA),
        appBar: AppBar(title: Text('Hall tickets')),
        body: BlocBuilder<ParentBloc, ParentState>(
          builder: (context, state) {
            final ready = state as ParentReady;
            final now = DateTime.now();
            final overdueTuition = ready.data.fees
                .where((fee) =>
                    fee.title.toLowerCase().contains('tuition') &&
                    fee.balance > 0 &&
                    fee.dueDate.isBefore(now))
                .toList()
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
            final blocked = overdueTuition.isNotEmpty;
            final overdueAmount =
                overdueTuition.fold<double>(0, (sum, fee) => sum + fee.balance);
            final overdueDays = blocked
                ? now.difference(overdueTuition.first.dueDate).inDays
                : 0;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
              children: [
                const _HallTicketHero(),
                if (blocked) ...[
                  const SizedBox(height: 16),
                  _HallTicketFeeWarning(
                    amount: overdueAmount,
                    overdueDays: overdueDays,
                    onPay: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const _ParentModulePage(
                          title: 'Fees',
                          child: FeesPage(),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 23),
                Text(blocked ? 'Current hall ticket' : 'Available hall ticket',
                    style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
                const SizedBox(height: 11),
                _HallTicketCard(
                  exam: _unitTestThreeTicket,
                  available: !blocked,
                  status: blocked ? 'BLOCKED' : 'ISSUED',
                  onTap: blocked
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const _HallTicketDetailPage(
                                exam: _unitTestThreeTicket,
                              ),
                            ),
                          ),
                ),
                const SizedBox(height: 22),
                const _ExamSchedulePanel(exam: _unitTestThreeTicket),
                const SizedBox(height: 23),
                Text('Previous hall tickets',
                    style:
                        TextStyleHelper.instance.title18BlackPlusJakartaSans),
                const SizedBox(height: 4),
                Text('View entry passes from completed examinations',
                    style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                const SizedBox(height: 11),
                _HallTicketCard(
                  exam: _termOneTicket,
                  available: true,
                  status: 'COMPLETED',
                  actionLabel: 'View previous ticket',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const _HallTicketDetailPage(
                        exam: _termOneTicket,
                        previous: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                _HallTicketCard(
                  exam: _unitTestTwoTicket,
                  available: true,
                  status: 'COMPLETED',
                  actionLabel: 'View previous ticket',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const _HallTicketDetailPage(
                        exam: _unitTestTwoTicket,
                        previous: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text('Upcoming issuance',
                    style:
                        TextStyleHelper.instance.title18BlackPlusJakartaSans),
                const SizedBox(height: 11),
                const _HallTicketCard(
                  exam: _HallTicketExam(
                    title: 'Quarterly Examination',
                    dates: '12 – 20 Oct 2026',
                    venue: 'Venue will be announced',
                    papers: [],
                  ),
                  available: false,
                  status: 'COMING SOON',
                ),
              ],
            );
          },
        ),
      );
}

class _HallTicketExam {
  const _HallTicketExam({
    required this.title,
    required this.dates,
    required this.venue,
    required this.papers,
  });
  final String title;
  final String dates;
  final String venue;
  final List<_HallTicketPaper> papers;
}

class _HallTicketPaper {
  const _HallTicketPaper(this.date, this.subject, this.time);
  final String date;
  final String subject;
  final String time;
}

class _HallTicketHero extends StatelessWidget {
  const _HallTicketHero();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF123D57), Color(0xFF087D87), Color(0xFF19A790)],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF087D87).withValues(alpha: .22),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: Colors.white12,
            child: Icon(Icons.badge_rounded, color: Colors.white, size: 29),
          ),
          SizedBox(width: 13),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('EXAM ENTRY PASSES',
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1)),
              SizedBox(height: 4),
              Text('Marcus Thorne',
                  style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: Colors.white)),
              Text('Grade 11 · Section B · Roll 042',
                  style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white70)),
            ]),
          ),
        ]),
      );
}

class _HallTicketFeeWarning extends StatelessWidget {
  const _HallTicketFeeWarning({
    required this.amount,
    required this.overdueDays,
    required this.onPay,
  });
  final double amount;
  final int overdueDays;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFECEB), Color(0xFFFFF6F0)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1A7A1)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFFFD7D3),
              child:
                  Icon(Icons.lock_rounded, color: Color(0xFFC73832), size: 20),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text('Hall ticket not generated',
                  style: TextStyleHelper.instance.body15BlackPlusJakartaSans.copyWith(color: Color(0xFF9D2C28))),
            ),
          ]),
          const SizedBox(height: 11),
          Text(
            'Tuition fee payment of ${money.format(amount)} is overdue by $overdueDays days. Clear the overdue tuition fee to generate the current hall ticket.',
            style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Color(0xFF85403B), height: 1.45),
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPay,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC73832)),
              icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
              label: Text('View tuition fee and pay'),
            ),
          ),
        ]),
      );
}

class _HallTicketCard extends StatelessWidget {
  const _HallTicketCard({
    required this.exam,
    required this.available,
    required this.status,
    this.actionLabel = 'View hall ticket',
    this.onTap,
  });
  final _HallTicketExam exam;
  final bool available;
  final String status;
  final String actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = available ? const Color(0xFF087D87) : const Color(0xFF94A3B8);
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE3E7EB)),
      ),
      child: Column(children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(Icons.confirmation_number_rounded, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(exam.title,
                  style: TextStyleHelper.instance.body15BlackPlusJakartaSans),
              const SizedBox(height: 3),
              Text(exam.dates,
                  style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: color)),
              Text(exam.venue,
                  style:
                      TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(status,
                style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: color)),
          ),
        ]),
        if (available) ...[
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.visibility_outlined),
              label: Text(actionLabel),
            ),
          ),
        ],
      ]),
    );
  }
}

class _ExamSchedulePanel extends StatelessWidget {
  const _ExamSchedulePanel({required this.exam});
  final _HallTicketExam exam;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE1E5E9)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE7F6F5),
              child: Icon(Icons.calendar_month_rounded,
                  color: Color(0xFF087D87), size: 20),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Exam schedule',
                        style: TextStyleHelper.instance.body16BlackPlusJakartaSans),
                    Text('Subject-wise dates and reporting time',
                        style:
                            TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                  ]),
            ),
          ]),
          const SizedBox(height: 14),
          ...exam.papers.asMap().entries.map((entry) {
            final paper = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: entry.key == exam.papers.length - 1
                    ? null
                    : const Border(
                        bottom: BorderSide(color: Color(0xFFEEF0F2))),
              ),
              child: Row(children: [
                Container(
                  width: 48,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(paper.date,
                      textAlign: TextAlign.center,
                      style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Color(0xFF087D87))),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(paper.subject,
                      style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans),
                ),
                Text(paper.time,
                    style:
                        TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              ]),
            );
          }),
        ]),
      );
}

class _HallTicketDetailPage extends StatelessWidget {
  const _HallTicketDetailPage({required this.exam, this.previous = false});
  final _HallTicketExam exam;
  final bool previous;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF5F6F8),
        appBar: AppBar(title: Text('${exam.title} hall ticket')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFDDE3E8)),
              ),
              child: Column(children: [
                const Icon(Icons.school_rounded,
                    color: Color(0xFF087D87), size: 34),
                const SizedBox(height: 8),
                Text('ORISON INTERNATIONAL SCHOOL',
                    textAlign: TextAlign.center,
                    style:
                        TextStyleHelper.instance.body13BlackPlusJakartaSans),
                const SizedBox(height: 3),
                Text('${exam.title.toUpperCase()} · HALL TICKET',
                    style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF087D87), letterSpacing: .7)),
                const SizedBox(height: 20),
                const Divider(height: 1),
                const SizedBox(height: 12),
                const _ReceiptDetailRow(
                    label: 'Student', value: 'Marcus Thorne'),
                const _ReceiptDetailRow(
                    label: 'Admission no.', value: 'EP-2024-0812'),
                const _ReceiptDetailRow(
                    label: 'Class', value: 'Grade 11 · Section B'),
                const _ReceiptDetailRow(label: 'Roll number', value: '042'),
                _ReceiptDetailRow(label: 'Exam dates', value: exam.dates),
                _ReceiptDetailRow(label: 'Exam venue', value: exam.venue),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F6F5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(children: [
                    const Icon(Icons.verified_rounded,
                        color: Color(0xFF087D87)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          previous
                              ? 'Previous hall ticket · School verified'
                              : 'Valid digital hall ticket · School verified',
                          style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF087D87))),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            _ExamSchedulePanel(exam: exam),
          ],
        ),
      );
}

