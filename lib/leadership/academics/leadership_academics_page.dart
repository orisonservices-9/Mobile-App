import 'package:orison_parent_app/leadership/academics/widgets/leadership_academics_shimmer.dart';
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
        appBar: AppBar(title: Text('Academics')),
        body: const LeadershipAcademicsShimmer(),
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

class LeadershipAcademicsPage extends StatelessWidget {
  const LeadershipAcademicsPage({required this.data, super.key});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F6FA),
          appBar: AppBar(
            title: Text('Academic intelligence',
                style: TextStyleHelper.instance.title17BlackPlusJakartaSans),
            actions: [
              IconButton(
                  tooltip: 'Academic report',
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Academic leadership report prepared'))),
                  icon: const Icon(Icons.ios_share_rounded)),
            ],
          ),
          body: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: _AcademicCommandHero(data: data),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                _AcademicFilter(
                    label: 'Term 1', icon: Icons.event_note_rounded),
                SizedBox(width: 8),
                _AcademicFilter(
                    label: 'All grades', icon: Icons.school_outlined),
                SizedBox(width: 8),
                _AcademicFilter(
                    label: 'Main campus', icon: Icons.location_on_outlined),
              ]),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    color: const Color(0xFFE8ECF3),
                    borderRadius: BorderRadius.circular(15)),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x16000000),
                          blurRadius: 8,
                          offset: Offset(0, 3))
                    ],
                  ),
                  labelColor: _midnight,
                  unselectedLabelColor: _muted,
                  labelStyle: TextStyleHelper.instance.body10_5BlackPlusJakartaSans,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Teachers'),
                    Tab(text: 'Students'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(children: [
                _AcademicOverviewTab(data: data),
                _TeacherPerformanceTab(data: data),
                _StudentPerformanceTab(data: data),
              ]),
            ),
          ]),
        ),
      );
}

class _AcademicCommandHero extends StatelessWidget {
  const _AcademicCommandHero({required this.data});
  final LeadershipSnapshot data;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF111C38), Color(0xFF274B8B)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
                color: Color(0x30101A35),
                blurRadius: 22,
                offset: Offset(0, 11)),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.auto_graph_rounded,
                  color: Color(0xFFFFD36B), size: 25),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ACADEMIC COMMAND CENTRE',
                        style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Color(0xFFAEC0E0), letterSpacing: .9)),
                    SizedBox(height: 3),
                    Text('Learning performance',
                        style: TextStyleHelper.instance.title19BlackPlusJakartaSans.copyWith(color: Colors.white)),
                  ]),
            ),
            const _Pill(text: 'LIVE', color: Color(0xFF43D6A3)),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: _HeroAcademicMetric(
                    value: '82.6%', label: 'School average')),
            Container(width: 1, height: 34, color: Colors.white24),
            Expanded(
                child: _HeroAcademicMetric(
                    value: '${data.academicRiskStudents}',
                    label: 'Need support')),
            Container(width: 1, height: 34, color: Colors.white24),
            Expanded(
                child: _HeroAcademicMetric(
                    value: '${data.openInterventions}',
                    label: 'Interventions')),
          ]),
        ]),
      );
}

class _HeroAcademicMetric extends StatelessWidget {
  const _HeroAcademicMetric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: TextStyleHelper.instance.title17BlackPlusJakartaSans.copyWith(color: Colors.white)),
        const SizedBox(height: 2),
        Text(label,
            textAlign: TextAlign.center,
            style: TextStyleHelper.instance.body8_5RegularPlusJakartaSans.copyWith(color: Color(0xFFBFCBE0))),
      ]);
}

class _AcademicFilter extends StatelessWidget {
  const _AcademicFilter({required this.label, required this.icon});
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFE2E6ED))),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 14, color: _royal),
            const SizedBox(width: 5),
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body8_5ExtraBoldPlusJakartaSans),
            ),
          ]),
        ),
      );
}

class _AcademicOverviewTab extends StatelessWidget {
  const _AcademicOverviewTab({required this.data});
  final LeadershipSnapshot data;
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        children: [
          const _AcademicInsightBanner(),
          const SizedBox(height: 18),
          const _SectionHeading(
              title: 'Grade performance',
              subtitle: 'Results, movement and student support demand'),
          const SizedBox(height: 10),
          ...data.academics.map((item) => _AcademicGradeCard(item: item)),
          const SizedBox(height: 8),
          _InterventionPanel(data: data),
        ],
      );
}

class _AcademicInsightBanner extends StatelessWidget {
  const _AcademicInsightBanner();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFFFF7E5), Color(0xFFFFFDF7)]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF0D59A)),
        ),
        child:
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.auto_awesome_rounded, color: Color(0xFFB17A00), size: 20),
          SizedBox(width: 9),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Director insight',
                  style:
                      TextStyleHelper.instance.body11_5BlackPlusJakartaSans),
              SizedBox(height: 3),
              Text(
                'Physics and Mathematics improved strongly. Grade 10-C Science and senior Chemistry require a joint teacher-coaching and student-support plan.',
                style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(height: 1.4, color: _muted),
              ),
            ]),
          ),
        ]),
      );
}

class _TeacherPerformanceTab extends StatelessWidget {
  const _TeacherPerformanceTab({required this.data});
  final LeadershipSnapshot data;
  @override
  Widget build(BuildContext context) {
    final improving =
        data.teacherPerformance.where((item) => item.resultGrowth > 0).length;
    final coaching =
        data.teacherPerformance.where((item) => item.resultGrowth < 0).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
      children: [
        Row(children: [
          Expanded(
              child: _AcademicSummaryCard(
                  label: 'Driving improvement',
                  value: '$improving teachers',
                  icon: Icons.trending_up_rounded,
                  color: _green)),
          const SizedBox(width: 9),
          Expanded(
              child: _AcademicSummaryCard(
                  label: 'Coaching priority',
                  value: '$coaching teachers',
                  icon: Icons.co_present_rounded,
                  color: SchoolBrand.primary)),
        ]),
        const SizedBox(height: 18),
        const _SectionHeading(
          title: 'Teacher impact',
          subtitle:
              'Student outcomes, lesson execution and intervention closure',
        ),
        const SizedBox(height: 10),
        ...data.teacherPerformance
            .map((item) => _TeacherPerformanceCard(item: item)),
      ],
    );
  }
}

class _StudentPerformanceTab extends StatefulWidget {
  const _StudentPerformanceTab({required this.data});
  final LeadershipSnapshot data;

  @override
  State<_StudentPerformanceTab> createState() => _StudentPerformanceTabState();
}

class _StudentPerformanceTabState extends State<_StudentPerformanceTab> {
  String filter = 'Needs attention';

  List<LeadershipStudentPerformance> get filtered {
    return widget.data.studentPerformance.where((item) {
      return _matchesStudentFilter(item, filter);
    }).toList()
      ..sort((a, b) {
        if (filter == 'Needs attention') return a.change.compareTo(b.change);
        if (filter == 'Improved') return b.change.compareTo(a.change);
        return b.average.compareTo(a.average);
      });
  }

  @override
  Widget build(BuildContext context) {
    final items = filtered.take(6).toList();
    final total = switch (filter) {
      'Improved' => widget.data.improvedStudentCount,
      'Needs attention' => widget.data.attentionStudentCount,
      'Top performers' => widget.data.topPerformerCount,
      _ => widget.data.totalStudents,
    };
    return CustomScrollView(
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
          sliver: SliverToBoxAdapter(child: _StudentDistributionPanel()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Row(children: [
              Expanded(
                  child: _AcademicSummaryCard(
                      label: 'Improved since last exam',
                      value: '${widget.data.improvedStudentCount}',
                      icon: Icons.trending_up_rounded,
                      color: _green)),
              const SizedBox(width: 9),
              Expanded(
                  child: _AcademicSummaryCard(
                      label: 'Need active attention',
                      value: '${widget.data.attentionStudentCount}',
                      icon: Icons.priority_high_rounded,
                      color: SchoolBrand.primary)),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              children: ['Needs attention', 'Improved', 'Top performers', 'All']
                  .map((label) => Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: filter == label,
                          onSelected: (_) => setState(() => filter = label),
                          showCheckmark: false,
                          selectedColor: _midnight,
                          labelStyle: TextStyleHelper.instance.body9_5ExtraBoldPlusJakartaSans.copyWith(color: filter == label ? Colors.white : _muted),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          sliver: SliverToBoxAdapter(
            child: _SectionHeading(
              title: filter,
              subtitle: '$total students in this school-wide segment',
            ),
          ),
        ),
        if (items.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: _EmptyPanel(
                  icon: Icons.search_off_rounded,
                  title: 'No matching student',
                  message:
                      'Try another name, class, subject or performance filter.'),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) =>
                  _StudentPerformanceCard(item: items[index]),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 30),
          sliver: SliverToBoxAdapter(
            child: OutlinedButton.icon(
              onPressed: () => _downloadStudentPerformanceReport(
                  context, widget.data, filter, filtered, total),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: _royal),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text('Download $filter PDF report'),
            ),
          ),
        ),
      ],
    );
  }
}

class _AcademicGradeCard extends StatelessWidget {
  const _AcademicGradeCard({required this.item});
  final AcademicClassInsight item;

  @override
  Widget build(BuildContext context) {
    final trendColor = item.trend >= 0 ? _green : SchoolBrand.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text(item.className,
                style:
                    TextStyleHelper.instance.body15BlackPlusJakartaSans),
          ),
          _Pill(
              text: '${item.trend >= 0 ? '+' : ''}${item.trend}%',
              color: trendColor),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: _MiniValue(
                  label: 'Pass rate',
                  value: '${item.passPercentage}%',
                  color: _green)),
          Expanded(
              child: _MiniValue(
                  label: 'Average', value: '${item.average}%', color: _royal)),
          Expanded(
              child: _MiniValue(
                  label: 'Need support',
                  value: '${item.supportStudents}',
                  color: SchoolBrand.primary)),
        ]),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(
            child: _SubjectSignal(
                icon: Icons.trending_up_rounded,
                label: 'Strongest',
                subject: item.topSubject,
                color: _green),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SubjectSignal(
                icon: Icons.support_rounded,
                label: 'Needs focus',
                subject: item.weakSubject,
                color: SchoolBrand.primary),
          ),
        ]),
      ]),
    );
  }
}

class _AcademicSummaryCard extends StatelessWidget {
  const _AcademicSummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E6ED)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 10),
          Text(value,
              style:
                  TextStyleHelper.instance.body15BlackPlusJakartaSans),
          const SizedBox(height: 2),
          Text(label, style: TextStyleHelper.instance.body8_5RegularPlusJakartaSans.copyWith(color: _muted)),
        ]),
      );
}

class _TeacherPerformanceCard extends StatelessWidget {
  const _TeacherPerformanceCard({required this.item});
  final LeadershipTeacherPerformance item;

  @override
  Widget build(BuildContext context) {
    final positive = item.resultGrowth >= 0;
    final signalColor = item.signal == 'Needs intervention'
        ? SchoolBrand.primary
        : item.signal == 'Coaching recommended'
            ? const Color(0xFFE89718)
            : _green;
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E6ED)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 14, offset: Offset(0, 6))
        ],
      ),
      child: Column(children: [
        Row(children: [
          Container(
            width: 45,
            height: 45,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [signalColor.withValues(alpha: .9), signalColor]),
                borderRadius: BorderRadius.circular(14)),
            child: Text(
              item.name
                  .split(' ')
                  .where((part) => part.isNotEmpty && !part.contains('.'))
                  .take(2)
                  .map((part) => part[0])
                  .join(),
              style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.name,
                  style: TextStyleHelper.instance.body13_5BlackPlusJakartaSans),
              const SizedBox(height: 2),
              Text('${item.subject} · ${item.classes}',
                  style: TextStyleHelper.instance.body9_5RegularPlusJakartaSans.copyWith(color: _muted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Row(children: [
              const Icon(Icons.star_rounded,
                  color: Color(0xFFFFB018), size: 16),
              const SizedBox(width: 2),
              Text('${item.rating}',
                  style: TextStyleHelper.instance.body11BlackPlusJakartaSans),
            ]),
            const SizedBox(height: 3),
            _Pill(text: item.signal, color: signalColor),
          ]),
        ]),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
              color: const Color(0xFFF6F7FA),
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Expanded(
                child: _MiniValue(
                    label: 'Student avg',
                    value: '${item.studentAverage}%',
                    color: _royal)),
            Expanded(
                child: _MiniValue(
                    label: 'Result growth',
                    value:
                        '${positive ? '+' : ''}${item.resultGrowth.toStringAsFixed(1)}%',
                    color: positive ? _green : SchoolBrand.primary)),
            Expanded(
                child: _MiniValue(
                    label: 'Plans complete',
                    value: '${item.lessonPlanCompletion.toStringAsFixed(0)}%',
                    color: const Color(0xFF7B5BC7))),
          ]),
        ),
        const SizedBox(height: 12),
        _ProgressLine(
            label: 'Support closed',
            value: item.studentSupportClosure,
            color: signalColor),
      ]),
    );
  }
}

class _StudentDistributionPanel extends StatelessWidget {
  const _StudentDistributionPanel();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E6ED)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('School performance distribution',
              style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
          const SizedBox(height: 3),
          Text('1,284 students · Term 1 latest assessment',
              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: _muted)),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(children: [
              Expanded(
                  flex: 28,
                  child:
                      ColoredBox(color: _green, child: SizedBox(height: 11))),
              Expanded(
                  flex: 49,
                  child:
                      ColoredBox(color: _royal, child: SizedBox(height: 11))),
              Expanded(
                  flex: 17,
                  child: ColoredBox(
                      color: Color(0xFFE89718), child: SizedBox(height: 11))),
              Expanded(
                  flex: 6,
                  child: ColoredBox(
                      color: SchoolBrand.primary, child: SizedBox(height: 11))),
            ]),
          ),
          const SizedBox(height: 13),
          Row(children: [
            Expanded(
                child: _DistributionKey(
                    label: 'Excellent', value: '28%', color: _green)),
            Expanded(
                child: _DistributionKey(
                    label: 'On track', value: '49%', color: _royal)),
            Expanded(
                child: _DistributionKey(
                    label: 'Support', value: '17%', color: Color(0xFFE89718))),
            Expanded(
                child: _DistributionKey(
                    label: 'Critical',
                    value: '6%',
                    color: SchoolBrand.primary)),
          ]),
        ]),
      );
}

class _DistributionKey extends StatelessWidget {
  const _DistributionKey(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: TextStyleHelper.instance.body12BlackPlusJakartaSans.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyleHelper.instance.body7_5RegularPlusJakartaSans.copyWith(color: _muted)),
      ]);
}

class _StudentPerformanceCard extends StatelessWidget {
  const _StudentPerformanceCard({required this.item});
  final LeadershipStudentPerformance item;

  @override
  Widget build(BuildContext context) {
    final positive = item.change >= 0;
    final signalColor = item.signal == 'Immediate support'
        ? SchoolBrand.primary
        : item.signal == 'Monitor closely'
            ? const Color(0xFFE89718)
            : _green;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E6ED)),
      ),
      child: Column(children: [
        Row(children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: signalColor.withValues(alpha: .1),
            child: Text(
                item.name.split(' ').map((part) => part[0]).take(2).join(),
                style:
                    TextStyle(color: signalColor, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.name,
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
              Text(item.className,
                  style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: _muted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${item.average}%',
                style:
                    TextStyleHelper.instance.body16BlackPlusJakartaSans),
            Text('${positive ? '+' : ''}${item.change.toStringAsFixed(1)}%',
                style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: positive ? _green : SchoolBrand.primary)),
          ]),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: _SubjectSignal(
                  icon: Icons.workspace_premium_rounded,
                  label: 'Strongest',
                  subject: item.strongestSubject,
                  color: _green)),
          const SizedBox(width: 8),
          Expanded(
              child: _SubjectSignal(
                  icon: Icons.support_rounded,
                  label: 'Needs support',
                  subject: item.supportSubject,
                  color: signalColor)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.how_to_reg_rounded, color: signalColor, size: 16),
          const SizedBox(width: 5),
          Text('${item.attendance}% attendance',
              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: _muted)),
          const Spacer(),
          _Pill(text: item.signal, color: signalColor),
        ]),
      ]),
    );
  }
}

bool _matchesStudentFilter(LeadershipStudentPerformance item, String filter) =>
    switch (filter) {
      'Improved' => item.change > 0,
      'Needs attention' => item.change < 0 || item.average < 70,
      'Top performers' => item.average >= 85,
      _ => true,
    };

Future<Uint8List> _buildStudentPerformancePdf(
  LeadershipSnapshot data,
  String category,
  List<LeadershipStudentPerformance> students,
  int total,
) async {
  final document = pw.Document(
    title: 'Orison $category student performance report',
    author: data.profile.schoolName,
  );
  final generated = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(32),
      header: (_) => pw.Container(
        padding: const pw.EdgeInsets.all(16),
        decoration: pw.BoxDecoration(
          color: PdfColor.fromHex('#101A35'),
          borderRadius: pw.BorderRadius.circular(10),
        ),
        child: pw.Row(children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(data.profile.schoolName.toUpperCase(),
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 3),
                pw.Text('Academic Intelligence - Director Report',
                    style: const pw.TextStyle(
                        color: PdfColors.grey300, fontSize: 9)),
              ],
            ),
          ),
          pw.Text(generated,
              style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 8)),
        ]),
      ),
      build: (_) => [
        pw.SizedBox(height: 20),
        pw.Text(category.toUpperCase(),
            style: pw.TextStyle(
                color: PdfColor.fromHex('#3157C8'),
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 1)),
        pw.SizedBox(height: 5),
        pw.Text('$total students in this school-wide performance segment',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Text(
          'Term 1 | All grades | ${data.profile.campus} | ${students.length} detailed priority records included',
          style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 9),
        ),
        pw.SizedBox(height: 20),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: .5),
          columnWidths: const {
            0: pw.FlexColumnWidth(1.6),
            1: pw.FlexColumnWidth(.9),
            2: pw.FlexColumnWidth(.7),
            3: pw.FlexColumnWidth(.7),
            4: pw.FlexColumnWidth(1.1),
            5: pw.FlexColumnWidth(1.1),
            6: pw.FlexColumnWidth(.8),
            7: pw.FlexColumnWidth(1.1),
          },
          children: [
            pw.TableRow(
              decoration: pw.BoxDecoration(color: PdfColor.fromHex('#EAF0FC')),
              children: [
                'Student',
                'Class',
                'Average',
                'Change',
                'Strongest',
                'Needs support',
                'Attendance',
                'Signal',
              ].map((value) => _academicPdfCell(value, header: true)).toList(),
            ),
            ...students.map(
              (item) => pw.TableRow(children: [
                _academicPdfCell(item.name),
                _academicPdfCell(item.className),
                _academicPdfCell('${item.average}%'),
                _academicPdfCell(
                    '${item.change >= 0 ? '+' : ''}${item.change.toStringAsFixed(1)}%'),
                _academicPdfCell(item.strongestSubject),
                _academicPdfCell(item.supportSubject),
                _academicPdfCell('${item.attendance}%'),
                _academicPdfCell(item.signal),
              ]),
            ),
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(7)),
          child: pw.Text(
            'Confidential leadership report. Use this information for academic intervention, teacher support and authorised school planning only.',
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 8),
          ),
        ),
      ],
    ),
  );
  return document.save();
}

pw.Widget _academicPdfCell(String value, {bool header = false}) => pw.Padding(
      padding: const pw.EdgeInsets.all(7),
      child: pw.Text(value,
          style: pw.TextStyle(
              fontSize: 8,
              fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal)),
    );

Future<void> _downloadStudentPerformanceReport(
  BuildContext context,
  LeadershipSnapshot data,
  String category,
  List<LeadershipStudentPerformance> students,
  int total,
) async {
  try {
    final filename =
        'orison_${category.toLowerCase().replaceAll(' ', '_')}_students.pdf';
    await Printing.sharePdf(
      bytes: await _buildStudentPerformancePdf(data, category, students, total),
      filename: filename,
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Unable to prepare the student performance PDF.')));
    }
  }
}

class _SubjectSignal extends StatelessWidget {
  const _SubjectSignal({
    required this.icon,
    required this.label,
    required this.subject,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String subject;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(13)),
        child: Row(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 7),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: TextStyleHelper.instance.body8_5RegularPlusJakartaSans.copyWith(color: _muted)),
              Text(subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans),
            ]),
          ),
        ]),
      );
}

class _InterventionPanel extends StatelessWidget {
  const _InterventionPanel({required this.data});
  final LeadershipSnapshot data;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F1),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFFFD3D3)),
        ),
        child: Row(children: [
          const CircleAvatar(
              backgroundColor: Color(0xFFFFDCDC),
              child: Icon(Icons.support_rounded, color: SchoolBrand.primary)),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${data.academicRiskStudents} intervention cases',
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
              const SizedBox(height: 3),
              Text(
                '7 have no parent meeting scheduled. Assign the academic coordinator today.',
                style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(height: 1.35, color: _muted),
              ),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: SchoolBrand.primary),
        ]),
      );
}

