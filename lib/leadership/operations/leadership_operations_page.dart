import 'package:orison_parent_app/leadership/operations/widgets/leadership_operations_shimmer.dart';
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
        appBar: AppBar(title: Text('Operations')),
        body: const LeadershipOperationsShimmer(),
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

class LeadershipOperationsPage extends StatelessWidget {
  const LeadershipOperationsPage({required this.data, super.key});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          const _PageHero(
            eyebrow: 'INSTITUTIONAL OPERATIONS',
            title: 'School operations',
            subtitle:
                'Finance, admissions, people, transport and service quality.',
            icon: Icons.domain_rounded,
          ),
          const SizedBox(height: 18),
          _OperationFinance(data: data),
          const SizedBox(height: 14),
          _AdmissionFunnel(data: data),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _OperationStatusCard(
                icon: Icons.directions_bus_rounded,
                title: 'Transport',
                value: '${data.transportOnTime}%',
                subtitle: '11 of 12 routes on time',
                color: const Color(0xFFE89718),
                onTap: () =>
                    _open(context, LeadershipTransportPage(data: data)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OperationStatusCard(
                icon: Icons.badge_rounded,
                title: 'Staff & HR',
                value: '${data.staffAttendance}%',
                subtitle: '5 requests pending',
                color: _royal,
                onTap: () => _open(context, LeadershipStaffPage(data: data)),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          _ServiceQualityPanel(data: data),
        ],
      );
}

class _OperationFinance extends StatelessWidget {
  const _OperationFinance({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => _open(context, LeadershipFinancePage(data: data)),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF17453A), Color(0xFF08775F)]),
            borderRadius: BorderRadius.circular(22),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.account_balance_wallet_rounded, color: Colors.white),
              SizedBox(width: 9),
              Text('Finance pulse',
                  style: TextStyleHelper.instance.body15BlackPlusJakartaSans.copyWith(color: Colors.white)),
              Spacer(),
              Icon(Icons.chevron_right_rounded, color: Colors.white),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: _DarkMetric(
                    label: 'COLLECTED TODAY',
                    value: _money.format(data.collectedToday)),
              ),
              Container(width: 1, height: 42, color: Colors.white24),
              const SizedBox(width: 15),
              Expanded(
                child: _DarkMetric(
                    label: 'OUTSTANDING',
                    value: _money.format(data.outstandingFees)),
              ),
            ]),
          ]),
        ),
      );
}

class _DarkMetric extends StatelessWidget {
  const _DarkMetric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyleHelper.instance.body8ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFFBAD7CF))),
          const SizedBox(height: 5),
          Text(value,
              style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white)),
        ],
      );
}

class _OperationStatusCard extends StatelessWidget {
  const _OperationStatusCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5E9F0)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 12),
            Text(title,
                style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: _muted)),
            const SizedBox(height: 2),
            Text(value,
                style:
                    TextStyleHelper.instance.title19BlackPlusJakartaSans),
            const SizedBox(height: 3),
            Text(subtitle,
                style: TextStyleHelper.instance.body8_5RegularPlusJakartaSans.copyWith(color: _muted)),
          ]),
        ),
      );
}

class _ServiceQualityPanel extends StatelessWidget {
  const _ServiceQualityPanel({required this.data});
  final LeadershipSnapshot data;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F1FF),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFDDD3FF)),
        ),
        child: Row(children: [
          CircleAvatar(
              backgroundColor: Color(0xFFE6DEFF),
              child:
                  Icon(Icons.support_agent_rounded, color: Color(0xFF7353C7))),
          SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Parent service quality · 4.6/5',
                  style:
                      TextStyleHelper.instance.body12_5BlackPlusJakartaSans),
              SizedBox(height: 3),
              Text('8 open requests · 2 escalated · median response 3h 18m',
                  style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: Color(0xFF7353C7)),
        ]),
      );
}

