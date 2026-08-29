import 'package:orison_parent_app/leadership/approvals/widgets/leadership_approvals_shimmer.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/brand_config.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/leadership/core/bloc/leadership_bloc.dart';
import 'package:orison_parent_app/leadership/core/models/leadership_models.dart';
import 'package:orison_parent_app/leadership/leadership_all_pages.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/shared/widgets/app_header.dart';
import 'package:orison_parent_app/shared/widgets/app_navbar.dart';

const _midnight = AppColors.midnight;
const _royal = AppColors.royal;
const _green = AppColors.success;
const _muted = AppColors.textMuted;
final _money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

void _open(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    this.action,
    this.onTap,
  });
  final String title;
  final String subtitle;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyleHelper.instance.title17BlackPlusJakartaSans),
            const SizedBox(height: 2),
            Text(subtitle,
                style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: _muted)),
          ]),
        ),
        if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
      ]);
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: AppDecorations.statusPill(color),
        child: Text(text,
            style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: color)),
      );
}

class _PageHero extends StatelessWidget {
  const _PageHero(
      {required this.eyebrow,
      required this.title,
      required this.subtitle,
      required this.icon});
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_midnight, Color(0xFF344C82)]),
          borderRadius: BorderRadius.circular(23),
          boxShadow: const [
            BoxShadow(
                color: Color(0x28101A35), blurRadius: 20, offset: Offset(0, 9))
          ],
        ),
        child: Row(children: [
          Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: const Color(0xFFFFD36B), size: 27)),
          const SizedBox(width: 13),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(eyebrow,
                    style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: Color(0xFFBFCBE2), letterSpacing: .8)),
                const SizedBox(height: 4),
                Text(title,
                    style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFFD4DCEC), height: 1.35)),
              ])),
        ]),
      );
}


class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel(
      {required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E9F0))),
        child: Row(children: [
          CircleAvatar(
              backgroundColor: const Color(0xFFEEF3FF),
              child: Icon(icon, color: _royal)),
          const SizedBox(width: 11),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: TextStyleHelper.instance.body12_5BlackPlusJakartaSans),
                const SizedBox(height: 3),
                Text(message,
                    style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(height: 1.4, color: _muted)),
              ])),
        ]),
      );
}


class _MiniValue extends StatelessWidget {
  const _MiniValue(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: TextStyleHelper.instance.body15BlackPlusJakartaSans.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: _muted)),
      ]);
}


class _BranchSnapshot extends StatelessWidget {
  const _BranchSnapshot({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) {
    final lowest = [...data.branches]
      ..sort((a, b) => a.health.compareTo(b.health));
    return InkWell(
      onTap: () =>
          _open(context, LeadershipBranchesPage(branches: data.branches)),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE5E9F0)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              backgroundColor: Color(0xFFEEF3FF),
              child: Icon(Icons.account_tree_rounded, color: _royal),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Branch performance',
                        style: TextStyleHelper.instance.body14BlackPlusJakartaSans),
                    Text('Compare health, attendance and collections',
                        style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
                  ]),
            ),
            Icon(Icons.chevron_right_rounded, color: _muted),
          ]),
          const SizedBox(height: 13),
          Row(children: [
            Expanded(
                child: _MiniValue(
                    label: 'Branches',
                    value: '${data.branches.length}',
                    color: _royal)),
            Expanded(
                child: _MiniValue(
                    label: 'Best health',
                    value:
                        '${data.branches.map((e) => e.health).reduce((a, b) => a > b ? a : b)}',
                    color: _green)),
            Expanded(
                child: _MiniValue(
                    label: 'Needs focus',
                    value: lowest.first.name.replaceAll(' Campus', ''),
                    color: SchoolBrand.primary)),
          ]),
        ]),
      ),
    );
  }
}


class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});
  final LeadershipAlert alert;

  @override
  Widget build(BuildContext context) {
    final color = alert.severity == 'High'
        ? SchoolBrand.primary
        : const Color(0xFFE89718);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13)),
          child: Icon(_domainIcon(alert.domain), color: color, size: 22),
        ),
        const SizedBox(width: 11),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(alert.title,
                    style: TextStyleHelper.instance.body12_5BlackPlusJakartaSans),
              ),
              _Pill(text: alert.severity, color: color),
            ]),
            const SizedBox(height: 5),
            Text(alert.detail,
                style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(height: 1.35, color: _muted)),
            const SizedBox(height: 7),
            Text(alert.actionLabel,
                style: TextStyleHelper.instance.body9_5BlackPlusJakartaSans.copyWith(color: color)),
          ]),
        ),
      ]),
    );
  }
}


class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.event});
  final LeadershipCalendarEvent event;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE5E9F0)),
        ),
        child: Row(children: [
          Container(
            width: 54,
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
                color: const Color(0xFFEEF3FF),
                borderRadius: BorderRadius.circular(12)),
            child: Text(event.time.replaceAll(' ', '\n'),
                textAlign: TextAlign.center,
                style: TextStyleHelper.instance.body8_5BlackPlusJakartaSans.copyWith(color: _royal)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event.title,
                  style: TextStyleHelper.instance.body12BlackPlusJakartaSans),
              const SizedBox(height: 3),
              Text('${event.location} · ${event.category}',
                  style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: _muted),
        ]),
      );
}


class _DivisionAttendanceCard extends StatelessWidget {
  const _DivisionAttendanceCard({required this.item});
  final AttendanceDivision item;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E9F0)),
        ),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Text(item.label,
                  style: TextStyleHelper.instance.body12_5BlackPlusJakartaSans),
            ),
            Text('${item.studentsPresent}/${item.totalStudents} students',
                style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
          ]),
          const SizedBox(height: 10),
          _ProgressLine(
              label: 'Students', value: item.studentRate, color: _royal),
          const SizedBox(height: 8),
          _ProgressLine(label: 'Staff', value: item.staffRate, color: _green),
        ]),
      );
}


class _ProgressLine extends StatelessWidget {
  const _ProgressLine(
      {required this.label, required this.value, required this.color});
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(
            width: 55,
            child: Text(label,
                style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 7,
              backgroundColor: const Color(0xFFE8ECF2),
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 9),
        SizedBox(
          width: 40,
          child: Text('${value.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: TextStyleHelper.instance.body9_5BlackPlusJakartaSans.copyWith(color: color)),
        ),
      ]);
}


class _AdmissionFunnel extends StatelessWidget {
  const _AdmissionFunnel({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) {
    final maximum = data.admissionFunnel.values.first.toDouble();
    return InkWell(
      onTap: () => _open(context, LeadershipAdmissionsPage(data: data)),
      borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFE5E9F0)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text('Admission funnel',
                  style: TextStyleHelper.instance.body14BlackPlusJakartaSans),
            ),
            _Pill(
                text: '${data.admissionConversion}% conversion', color: _royal),
          ]),
          const SizedBox(height: 13),
          ...data.admissionFunnel.entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  SizedBox(
                      width: 78,
                      child: Text(entry.key,
                          style:
                              TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted))),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: LinearProgressIndicator(
                        value: entry.value / maximum,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE9EDF4),
                        color: _royal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  SizedBox(
                    width: 32,
                    child: Text('${entry.value}',
                        textAlign: TextAlign.right,
                        style: TextStyleHelper.instance.body10BlackPlusJakartaSans),
                  ),
                ]),
              )),
        ]),
      ),
    );
  }
}


IconData _domainIcon(String domain) => switch (domain) {
      'Academics' => Icons.school_rounded,
      'Finance' => Icons.account_balance_wallet_rounded,
      'Transport' => Icons.directions_bus_rounded,
      'Staff' => Icons.badge_rounded,
      'Admissions' => Icons.person_add_alt_1_rounded,
      'Service' => Icons.support_agent_rounded,
      'Security' => Icons.security_rounded,
      _ => Icons.warning_amber_rounded,
    };

String _compactMoney(double amount) {
  if (amount >= 100000) return '₹${(amount / 100000).toStringAsFixed(2)}L';
  if (amount >= 1000) return '₹${(amount / 1000).toStringAsFixed(0)}K';
  return _money.format(amount);
}

class LeadershipApprovalsPage extends StatelessWidget {
  const LeadershipApprovalsPage({this.embedded = false, super.key});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final content = BlocBuilder<LeadershipBloc, LeadershipState>(
      builder: (context, state) {
        if (state is! LeadershipReady) {
          return const LeadershipApprovalsShimmer();
        }
        final approvals = state.data.approvals;
        final pending =
            approvals.where((item) => item.status == 'Pending').toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _PageHero(
              eyebrow: 'DECISION QUEUE',
              title: '${pending.length} requests waiting',
              subtitle:
                  'Only policy, financial and structural decisions requiring your authority.',
              icon: Icons.approval_rounded,
            ),
            const SizedBox(height: 12),
            const _ApprovalGovernanceNotice(),
            const SizedBox(height: 18),
            if (pending.isEmpty)
              const _EmptyPanel(
                icon: Icons.task_alt_rounded,
                title: 'All caught up',
                message: 'There are no pending leadership approvals.',
              )
            else
              ...pending.map((item) => _ApprovalCard(item: item)),
            if (approvals.any((item) => item.status != 'Pending')) ...[
              const SizedBox(height: 18),
              const _SectionHeading(
                  title: 'Recently decided',
                  subtitle: 'Recorded in the leadership audit trail'),
              const SizedBox(height: 10),
              ...approvals
                  .where((item) => item.status != 'Pending')
                  .map((item) => _ApprovalCard(item: item)),
            ],
          ],
        );
      },
    );
    if (embedded) return content;
    return Scaffold(
      appBar: AppBar(title: Text('Approvals')),
      body: content,
    );
  }
}

class _ApprovalGovernanceNotice extends StatelessWidget {
  const _ApprovalGovernanceNotice();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFF1D99C)),
        ),
        child: Row(children: [
          Icon(Icons.verified_user_rounded, color: Color(0xFFB17A00), size: 21),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Routine attendance, marks, payment proofs and normal leave stay with their responsible teams.',
              style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(height: 1.35, color: _muted),
            ),
          ),
        ]),
      );
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({required this.item});
  final LeadershipApproval item;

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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _Pill(text: item.type, color: _royal),
          const SizedBox(width: 6),
          _Pill(
              text: '${item.risk} risk',
              color: item.risk == 'Critical' || item.risk == 'High'
                  ? SchoolBrand.primary
                  : const Color(0xFFE89718)),
          const Spacer(),
          Text(item.timeLabel,
              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: _muted)),
        ]),
        const SizedBox(height: 11),
        Text(item.title,
            style: TextStyleHelper.instance.body14BlackPlusJakartaSans),
        const SizedBox(height: 4),
        Text(item.subtitle,
            style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: _muted)),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.person_outline_rounded, size: 16, color: _muted),
          const SizedBox(width: 5),
          Expanded(
            child: Text(item.submittedBy,
                style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
          ),
          if (item.amount != null)
            Text(_money.format(item.amount),
                style:
                    TextStyleHelper.instance.body13BlackPlusJakartaSans),
        ]),
        const SizedBox(height: 9),
        InkWell(
          onTap: () => _showApprovalDetails(context, item),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.fact_check_outlined, size: 17, color: _royal),
              const SizedBox(width: 7),
              Expanded(
                child: Text('Review context, impact and evidence',
                    style:
                        TextStyleHelper.instance.body9_5ExtraBoldPlusJakartaSans),
              ),
              const Icon(Icons.chevron_right_rounded, size: 18, color: _muted),
            ]),
          ),
        ),
        if (pending) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () =>
                  _confirmApprovalDecision(context, item, 'Needs changes'),
              icon: const Icon(Icons.rate_review_outlined, size: 17),
              label: Text('Request clarification or changes'),
            ),
          ),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    _confirmApprovalDecision(context, item, 'Rejected'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: SchoolBrand.primary),
                icon: const Icon(Icons.close_rounded, size: 18),
                label: Text('Reject'),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: FilledButton.icon(
                onPressed: () =>
                    _confirmApprovalDecision(context, item, 'Approved'),
                style: FilledButton.styleFrom(backgroundColor: _green),
                icon: const Icon(Icons.done_rounded, size: 18),
                label: Text('Approve'),
              ),
            ),
          ]),
        ] else ...[
          const SizedBox(height: 12),
          _Pill(
              text: item.status,
              color: item.status == 'Approved' ? _green : SchoolBrand.primary),
        ],
      ]),
    );
  }
}

void _showApprovalDetails(BuildContext context, LeadershipApproval item) {
  final rootContext = context;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => DraggableScrollableSheet(
      initialChildSize: .84,
      minChildSize: .6,
      maxChildSize: .94,
      expand: false,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
        children: [
          Center(
            child: Container(
              width: 42,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD8DCE4),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(children: [
            _Pill(text: item.type, color: _royal),
            const SizedBox(width: 7),
            _Pill(text: '${item.risk} risk', color: SchoolBrand.primary),
          ]),
          const SizedBox(height: 12),
          Text(item.title,
              style:
                  TextStyleHelper.instance.title21BlackPlusJakartaSans),
          const SizedBox(height: 5),
          Text(item.subtitle,
              style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: _muted)),
          const SizedBox(height: 18),
          if (item.currentValue != null || item.proposedValue != null)
            Row(children: [
              Expanded(
                child: _DecisionValue(
                  label: 'CURRENT',
                  value: item.currentValue ?? 'Not set',
                  color: _muted,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 7),
                child: Icon(Icons.arrow_forward_rounded, color: _royal),
              ),
              Expanded(
                child: _DecisionValue(
                  label: 'PROPOSED',
                  value: item.proposedValue ?? 'Requested',
                  color: _green,
                ),
              ),
            ]),
          const SizedBox(height: 17),
          _ApprovalDetailRow(
              icon: Icons.notes_rounded, label: 'Reason', value: item.reason),
          _ApprovalDetailRow(
              icon: Icons.hub_rounded,
              label: 'Institutional impact',
              value: item.impact),
          _ApprovalDetailRow(
              icon: Icons.gavel_rounded,
              label: 'Why your approval is required',
              value: item.policyTrigger),
          _ApprovalDetailRow(
              icon: Icons.person_outline_rounded,
              label: 'Requested by',
              value: '${item.submittedBy} · ${item.timeLabel}'),
          _ApprovalDetailRow(
              icon: Icons.attach_file_rounded,
              label: 'Evidence',
              value:
                  '${item.attachmentCount} supporting attachment${item.attachmentCount == 1 ? '' : 's'}'),
          _ApprovalDetailRow(
              icon: Icons.schedule_rounded,
              label: 'Decision timeline',
              value: item.dueLabel),
          if (item.status == 'Pending') ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _confirmApprovalDecision(rootContext, item, 'Approved');
                },
                style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    minimumSize: const Size.fromHeight(52)),
                icon: const Icon(Icons.verified_rounded),
                label: Text('Continue to secure decision'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

Future<void> _confirmApprovalDecision(
    BuildContext context, LeadershipApproval item, String decision) async {
  final note = TextEditingController();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('$decision request?'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(
          decision == 'Approved'
              ? 'This decision will be recorded against your leadership identity.'
              : 'Add a clear reason so the requesting team knows the next action.',
          style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: _muted),
        ),
        const SizedBox(height: 13),
        TextField(
          controller: note,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: decision == 'Approved'
                ? 'Decision note (optional)'
                : 'Reason / required changes',
            prefixIcon: const Icon(Icons.edit_note_rounded),
          ),
        ),
        if (item.requiresReauthentication) ...[
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.face_rounded, color: _green, size: 19),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                  'Face ID or device PIN confirmation will protect this decision.',
                  style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
            ),
          ]),
        ],
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (decision != 'Approved' && note.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Add a reason for this decision.')));
              return;
            }
            Navigator.pop(dialogContext, true);
          },
          style: FilledButton.styleFrom(
              backgroundColor:
                  decision == 'Approved' ? _green : SchoolBrand.primary),
          child: Text(decision),
        ),
      ],
    ),
  );
  note.dispose();
  if (confirmed == true && context.mounted) {
    context
        .read<LeadershipBloc>()
        .add(LeadershipApprovalDecided(item.id, decision));
  }
}

class _DecisionValue extends StatelessWidget {
  const _DecisionValue(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(15)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyleHelper.instance.body7_5BlackPlusJakartaSans.copyWith(color: color)),
          const SizedBox(height: 5),
          Text(value,
              style:
                  TextStyleHelper.instance.body11BlackPlusJakartaSans),
        ]),
      );
}

class _ApprovalDetailRow extends StatelessWidget {
  const _ApprovalDetailRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFEEF3FF),
              child: Icon(icon, color: _royal, size: 18)),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: _muted)),
              const SizedBox(height: 3),
              Text(value.isEmpty ? 'Not provided' : value,
                  style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(height: 1.35)),
            ]),
          ),
        ]),
      );
}

