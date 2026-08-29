import 'package:orison_parent_app/leadership/insights/widgets/leadership_insights_shimmer.dart';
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
    final state = context.watch<LeadershipBloc>().state;
    if (state is! LeadershipReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Strategic insights')),
        body: const LeadershipInsightsShimmer(),
      );
    }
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

class LeadershipInsightsPage extends StatelessWidget {
  const LeadershipInsightsPage({required this.data, super.key});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          _PageHero(
            eyebrow: 'SCHOOL INTELLIGENCE',
            title: 'Leadership insights',
            subtitle:
                'One verified view of academics, finance, admissions, people and operations.',
            icon: Icons.insights_rounded,
          ),
          const SizedBox(height: 18),
          const _SectionHeading(
            title: 'Performance domains',
            subtitle: 'Tap any area for its executive breakdown',
          ),
          const SizedBox(height: 11),
          _InsightDomainCard(
            icon: Icons.school_rounded,
            title: 'Academic health',
            value: '${data.academicRiskStudents} at risk',
            detail:
                '${data.openInterventions} open interventions · ${data.syllabusUnitsBehind} syllabus units behind',
            color: SchoolBrand.primary,
            onTap: () => _open(context, LeadershipAcademicsPage(data: data)),
          ),
          _InsightDomainCard(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Collection intelligence',
            value: '${data.collectionProgress}% of target',
            detail:
                '${_money.format(data.outstandingFees)} outstanding · ${data.overdueFeeAccounts} overdue accounts',
            color: _green,
            onTap: () => _open(context, LeadershipFinancePage(data: data)),
          ),
          _InsightDomainCard(
            icon: Icons.person_add_alt_1_rounded,
            title: 'Admissions health',
            value: '${data.admissionConversion}% conversion',
            detail:
                '${data.staleAdmissionLeads} leads without follow-up for 48+ hours',
            color: const Color(0xFFE47A27),
            onTap: () => _open(context, LeadershipAdmissionsPage(data: data)),
          ),
          _InsightDomainCard(
            icon: Icons.groups_rounded,
            title: 'People & capacity',
            value: '${data.staffAttendance}% present',
            detail:
                '${data.substitutionGaps} substitution gaps · 4 open positions',
            color: const Color(0xFF7B5BC7),
            onTap: () => _open(context, LeadershipStaffPage(data: data)),
          ),
          _InsightDomainCard(
            icon: Icons.directions_bus_rounded,
            title: 'Transport & safety',
            value: '${data.transportOnTime}% on time',
            detail:
                '${data.delayedRoutes} delayed route · ${data.securityIncidents} safety incidents',
            color: const Color(0xFFE89718),
            onTap: () => _open(context, LeadershipTransportPage(data: data)),
          ),
          _InsightDomainCard(
            icon: Icons.support_agent_rounded,
            title: 'Parent service quality',
            value: '${data.criticalParentTickets} escalations',
            detail: '4.6/5 satisfaction · median response 3h 18m',
            color: const Color(0xFF087E8B),
            onTap: () => _open(
              context,
              const LeadershipGenericPage(
                title: 'Service escalations',
                icon: Icons.support_agent_rounded,
                headline: 'Parent service command',
                detail:
                    'Prioritised complaints, callback requests, ownership, response SLA and closure quality.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          _BranchSnapshot(data: data),
        ],
      );
}

class _InsightDomainCard extends StatelessWidget {
  const _InsightDomainCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.detail,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String value;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E9F0)),
          ),
          child: Row(children: [
            Container(
              width: 47,
              height: 47,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: _muted)),
                    const SizedBox(height: 2),
                    Text(value,
                        style: TextStyleHelper.instance.body15BlackPlusJakartaSans),
                    const SizedBox(height: 3),
                    Text(detail,
                        style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(height: 1.3, color: _muted)),
                  ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: _muted),
          ]),
        ),
      );
}

