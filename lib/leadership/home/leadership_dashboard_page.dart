import 'package:orison_parent_app/leadership/home/widgets/leadership_home_shimmer.dart';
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

class LeadershipDashboardPage extends StatelessWidget {
  const LeadershipDashboardPage({required this.data, super.key});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) {
    final openAlerts = data.alerts.where((item) => !item.resolved).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _LeadershipHero(data: data),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: _ExecutiveMetric(
              icon: Icons.how_to_reg_rounded,
              label: 'Students present',
              value: '${data.studentAttendance}%',
              trend: '+1.4% vs avg',
              color: _green,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ExecutiveMetric(
              icon: Icons.groups_rounded,
              label: 'Staff present',
              value: '${data.staffAttendance}%',
              trend: '${data.totalStaff} total staff',
              color: _royal,
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: _ExecutiveMetric(
              icon: Icons.payments_rounded,
              label: 'Collected today',
              value: _compactMoney(data.collectedToday),
              trend: '₹42K above target',
              color: const Color(0xFF8B5DC7),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ExecutiveMetric(
              icon: Icons.person_add_alt_1_rounded,
              label: 'Admission conversion',
              value: '${data.admissionConversion}%',
              trend: '+6.2% this month',
              color: const Color(0xFFE47A27),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        _DailyPulsePanel(data: data),
        const SizedBox(height: 24),
        _SectionHeading(
          title: 'Priority action centre',
          subtitle: '${openAlerts.length} issues need leadership attention',
          action: 'View all',
          onTap: () =>
              _open(context, LeadershipAlertsPage(alerts: data.alerts)),
        ),
        const SizedBox(height: 11),
        ...openAlerts.take(3).map((alert) => _AlertCard(alert: alert)),
        const SizedBox(height: 22),
        _ApprovalPreview(data: data),
        const SizedBox(height: 22),
        _BranchSnapshot(data: data),
        const SizedBox(height: 22),
        const _SectionHeading(
          title: 'Today’s leadership calendar',
          subtitle: 'Meetings, reviews and institutional commitments',
        ),
        const SizedBox(height: 11),
        ...data.events.map((event) => _CalendarCard(event: event)),
        const SizedBox(height: 20),
        _ExecutiveInsight(data: data),
      ],
    );
  }
}

class _DailyPulsePanel extends StatelessWidget {
  const _DailyPulsePanel({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        Icons.school_rounded,
        '${data.academicRiskStudents}',
        'At-risk students',
        SchoolBrand.primary
      ),
      (
        Icons.menu_book_rounded,
        '${data.syllabusUnitsBehind}',
        'Units behind',
        const Color(0xFFE89718)
      ),
      (
        Icons.phone_missed_rounded,
        '${data.staleAdmissionLeads}',
        'Stale leads',
        const Color(0xFF7B5BC7)
      ),
      (
        Icons.support_agent_rounded,
        '${data.criticalParentTickets}',
        'SLA escalations',
        const Color(0xFF087E8B)
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F9),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE0E5EE)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.radar_rounded, color: _royal, size: 19),
          SizedBox(width: 8),
          Text('Today at a glance',
              style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
          Spacer(),
          _Pill(text: 'LIVE', color: _green),
        ]),
        const SizedBox(height: 14),
        Row(
          children: items
              .map((item) => Expanded(
                    child: Column(children: [
                      Icon(item.$1, color: item.$4, size: 21),
                      const SizedBox(height: 5),
                      Text(item.$2,
                          style: TextStyleHelper.instance.body15BlackPlusJakartaSans),
                      const SizedBox(height: 2),
                      Text(item.$3,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyleHelper.instance.body7_5RegularPlusJakartaSans.copyWith(height: 1.2, color: _muted)),
                    ]),
                  ))
              .toList(),
        ),
      ]),
    );
  }
}

class _LeadershipHero extends StatelessWidget {
  const _LeadershipHero({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_midnight, Color(0xFF253C73), Color(0xFF744049)],
          ),
          borderRadius: BorderRadius.circular(27),
          boxShadow: const [
            BoxShadow(
                color: Color(0x35101A35),
                blurRadius: 26,
                offset: Offset(0, 13)),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('GOOD MORNING',
                      style: TextStyleHelper.instance.body9_5BlackPlusJakartaSans.copyWith(color: Color(0xFFBFCBE2), letterSpacing: 1.2)),
                  const SizedBox(height: 5),
                  Text(data.profile.name,
                      style: TextStyleHelper.instance.title23BlackPlusJakartaSans.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('${data.profile.designation} · ${data.profile.campus}',
                      style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFFD8E0EF))),
                ],
              ),
            ),
            SizedBox(
              width: 75,
              height: 75,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(
                  value: data.schoolHealth / 100,
                  strokeWidth: 7,
                  backgroundColor: Colors.white12,
                  color: const Color(0xFFFFD36B),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${data.schoolHealth}',
                      style: TextStyleHelper.instance.title19BlackPlusJakartaSans.copyWith(color: Colors.white)),
                  Text('HEALTH',
                      style: TextStyleHelper.instance.body7ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFFCCD6E8))),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .11),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: Colors.white.withValues(alpha: .12)),
            ),
            child: Row(children: [
              const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFFFFD36B), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${data.totalStudents} students · ${data.totalStaff} staff · ${data.pendingApprovals} approvals waiting',
                  style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: Colors.white),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ]),
          ),
        ]),
      );
}

class _ExecutiveMetric extends StatelessWidget {
  const _ExecutiveMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.trend,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final String trend;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E9F0)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const Spacer(),
            const Icon(Icons.more_horiz_rounded, color: Color(0xFFBBC2CE)),
          ]),
          const SizedBox(height: 12),
          Text(value,
              style:
                  TextStyleHelper.instance.title20BlackPlusJakartaSans),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyleHelper.instance.body10_5BoldPlusJakartaSans.copyWith(color: _muted)),
          const SizedBox(height: 5),
          Text(trend,
              style: TextStyleHelper.instance.body8_5ExtraBoldPlusJakartaSans.copyWith(color: color)),
        ]),
      );
}

class _ApprovalPreview extends StatelessWidget {
  const _ApprovalPreview({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) {
    final pending =
        data.approvals.where((item) => item.status == 'Pending').toList();
    return InkWell(
      onTap: () => _open(context, const LeadershipApprovalsPage()),
      borderRadius: BorderRadius.circular(23),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
            color: _midnight, borderRadius: BorderRadius.circular(23)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white12,
              child: Icon(Icons.approval_rounded,
                  color: Color(0xFFFFD36B), size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Approvals waiting',
                      style: TextStyleHelper.instance.body15BlackPlusJakartaSans.copyWith(color: Colors.white)),
                  Text('Review requests without leaving the app',
                      style:
                          TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: Color(0xFFBFC9DC))),
                ],
              ),
            ),
            Text('${pending.length}',
                style: TextStyleHelper.instance.heading25BlackPlusJakartaSans.copyWith(color: Colors.white)),
          ]),
          const SizedBox(height: 14),
          ...pending.take(2).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  const Icon(Icons.circle, color: Color(0xFFFFD36B), size: 7),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(item.title,
                        style: TextStyleHelper.instance.body10_5SemiBoldPlusJakartaSans.copyWith(color: Colors.white)),
                  ),
                  Text(item.timeLabel,
                      style: TextStyleHelper.instance.body8_5RegularPlusJakartaSans.copyWith(color: Color(0xFFBFC9DC))),
                ]),
              )),
        ]),
      ),
    );
  }
}

class _ExecutiveInsight extends StatelessWidget {
  const _ExecutiveInsight({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFFFF8E8), Color(0xFFFFF1D1)]),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFF5DBA0)),
        ),
        child:
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.auto_awesome_rounded, color: Color(0xFFB17A00)),
          SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Leadership insight',
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
              SizedBox(height: 4),
              Text(
                'Attendance and admissions are trending upward. Academic intervention in Grade 10-C and fee follow-up should remain this week’s priorities.',
                style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(height: 1.45, color: _muted),
              ),
            ]),
          ),
        ]),
      );
}

