import 'package:flutter/material.dart';
import '../look.dart';
import 'package:intl/intl.dart';

import '../models/leadership_models.dart';
import '../school_brand.dart';

const _navy = Color(0xFF101A35);
const _blue = Color(0xFF3157C8);
const _green = Color(0xFF07966C);
const _orange = Color(0xFFE89718);
const _muted = Color(0xFF68758A);

void _done(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class DirectorActionCentrePage extends StatefulWidget {
  const DirectorActionCentrePage({required this.data, super.key});
  final LeadershipSnapshot data;

  @override
  State<DirectorActionCentrePage> createState() =>
      _DirectorActionCentrePageState();
}

class _DirectorActionCentrePageState extends State<DirectorActionCentrePage> {
  String branch = 'All campuses';
  String period = 'Today';
  final completed = <String>{};

  @override
  Widget build(BuildContext context) {
    final actions = const [
      (
        'fees',
        'Fee recovery review',
        'Accounts Manager · Meera Shah',
        'Today, 3:00 PM',
        '86 overdue accounts',
        'Approve follow-up plan'
      ),
      (
        'attendance',
        'Missing attendance registers',
        'Academic Coordinator · Arun Kumar',
        'Today, 11:30 AM',
        '3 classes not submitted',
        'Notify owners'
      ),
      (
        'staff',
        'Morning substitution gaps',
        'HR Manager · Rahul Verma',
        'Before Period 1',
        '2 faculty leave overlaps',
        'Approve substitutions'
      ),
      (
        'bus',
        'Route 07 delay response',
        'Transport Manager · S. Reddy',
        'Within 25 minutes',
        '18 minutes behind schedule',
        'Send parent update'
      ),
      (
        'admission',
        'Stale admission leads',
        'Admissions Head · Priya Nair',
        'Today, 5:00 PM',
        '6 leads untouched for 48+ hours',
        'Assign counsellors'
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Director action centre')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _Hero(
            title:
                '${actions.length - completed.length} actions need ownership',
            subtitle: 'Verified priorities across $branch · $period',
            icon: Icons.task_alt_rounded),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: _selector(
                  'Campus',
                  branch,
                  ['All campuses', ...widget.data.branches.map((e) => e.name)],
                  (v) => setState(() => branch = v!))),
          const SizedBox(width: 9),
          Expanded(
              child: _selector(
                  'Period',
                  period,
                  const ['Today', 'This week', 'This month'],
                  (v) => setState(() => period = v!))),
        ]),
        const SizedBox(height: 12),
        const _Freshness(
            source: 'School ERP, GPS and service desk',
            owner: 'System integration service'),
        const SizedBox(height: 16),
        ...actions
            .where((a) => !completed.contains(a.$1))
            .map((a) => _ActionCard(
                  title: a.$2,
                  owner: a.$3,
                  deadline: a.$4,
                  evidence: a.$5,
                  action: a.$6,
                  onTap: () => setState(() {
                    completed.add(a.$1);
                    _done(context, '${a.$2} recorded in the audit trail.');
                  }),
                )),
        if (completed.isNotEmpty)
          Text('${completed.length} actions completed in this review',
              style:
                  const TextStyle(color: _green, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class DirectorAdmissionsCrmPage extends StatefulWidget {
  const DirectorAdmissionsCrmPage({super.key});
  @override
  State<DirectorAdmissionsCrmPage> createState() =>
      _DirectorAdmissionsCrmPageState();
}

class _DirectorAdmissionsCrmPageState extends State<DirectorAdmissionsCrmPage> {
  String stage = 'All stages';
  final contacted = <String>{};
  static const leads = [
    (
      'ADM-218',
      'Ishaan Verma · Class 6',
      'Assessment',
      'Website',
      'Nandini · Counsellor',
      '52 hours ago',
      'High'
    ),
    (
      'ADM-231',
      'Sara Ali · Class 3',
      'Offer',
      'Parent referral',
      'Rohit · Counsellor',
      '28 hours ago',
      'Medium'
    ),
    (
      'ADM-245',
      'Vihaan Rao · Class 9',
      'Inquiry',
      'School event',
      'Unassigned',
      '3 days ago',
      'Critical'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = stage == 'All stages'
        ? leads
        : leads.where((e) => e.$3 == stage).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Admission lead command')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const _Hero(
            title: 'Admissions CRM',
            subtitle:
                'Lead source, ownership, ageing, capacity and next action',
            icon: Icons.person_search_rounded),
        const SizedBox(height: 12),
        _selector(
            'Stage',
            stage,
            const ['All stages', 'Inquiry', 'Assessment', 'Offer'],
            (v) => setState(() => stage = v!)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _Metric('Available seats', '112', _green)),
          SizedBox(width: 8),
          Expanded(child: _Metric('Target gap', '47', _orange)),
          SizedBox(width: 8),
          Expanded(child: _Metric('48h+ stale', '6', SchoolBrand.primary))
        ]),
        const SizedBox(height: 14),
        ...visible.map((lead) => Card(
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                            child: Text(lead.$2,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900))),
                        _Tag(
                            lead.$7,
                            lead.$7 == 'Critical'
                                ? SchoolBrand.primary
                                : _orange)
                      ]),
                      const SizedBox(height: 5),
                      Text('${lead.$1} · ${lead.$3} · Source: ${lead.$4}',
                          style: const TextStyle(fontSize: 12, color: _muted)),
                      Text('Owner: ${lead.$5} · Last contact ${lead.$6}',
                          style:
                              const TextStyle(fontSize: 11.5, color: _muted)),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                            child: OutlinedButton(
                                onPressed: () =>
                                    _done(context, 'Lead reassignment opened.'),
                                child: const Text('Reassign'))),
                        const SizedBox(width: 8),
                        Expanded(
                            child: FilledButton(
                                onPressed: contacted.contains(lead.$1)
                                    ? null
                                    : () =>
                                        setState(() => contacted.add(lead.$1)),
                                child: Text(contacted.contains(lead.$1)
                                    ? 'Contact logged'
                                    : 'Log follow-up')))
                      ])
                    ])))),
      ]),
    );
  }
}

class DirectorAttendanceCompliancePage extends StatefulWidget {
  const DirectorAttendanceCompliancePage({super.key});
  @override
  State<DirectorAttendanceCompliancePage> createState() =>
      _DirectorAttendanceCompliancePageState();
}

class _DirectorAttendanceCompliancePageState
    extends State<DirectorAttendanceCompliancePage> {
  DateTime date = DateUtils.dateOnly(DateTime.now());
  final notified = <String>{};

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Attendance compliance')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const _Hero(
              title: 'Register & exception control',
              subtitle:
                  'Submission status, chronic absence, late arrival and correction audit',
              icon: Icons.fact_check_rounded),
          const SizedBox(height: 12),
          OutlinedButton.icon(
              onPressed: () async {
                final value = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate:
                        DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now());
                if (value != null) setState(() => date = value);
              },
              icon: const Icon(Icons.calendar_month_rounded),
              label: Text(DateFormat('EEE, dd MMM yyyy').format(date))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _Metric('Submitted', '42/45', _green)),
            SizedBox(width: 8),
            Expanded(child: _Metric('Late arrivals', '37', _orange)),
            SizedBox(width: 8),
            Expanded(
                child: _Metric('Chronic absence', '14', SchoolBrand.primary))
          ]),
          const SizedBox(height: 14),
          ...const [
            (
              'Class 8-C',
              'Class Teacher · Kavya Rao',
              'Not submitted',
              'Submission due 9:15 AM'
            ),
            (
              'Class 10-B',
              'Mathematics · Ajay Singh',
              'Correction pending',
              '2 status changes need approval'
            ),
            (
              'Class 6-A',
              'Class Teacher · Neha Das',
              'Submitted late',
              'Submitted at 10:04 AM'
            ),
          ].map((e) => ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE5E9F0))),
                title: Text(e.$1,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('${e.$2}\n${e.$4}',
                    style: const TextStyle(fontSize: 11.5)),
                trailing: TextButton(
                    onPressed: notified.contains(e.$1)
                        ? null
                        : () => setState(() => notified.add(e.$1)),
                    child:
                        Text(notified.contains(e.$1) ? 'Notified' : 'Notify')),
              )),
          const SizedBox(height: 12),
          const _Freshness(
              source: 'Class attendance registers',
              owner: 'Academic office · last sync 09:32 AM'),
        ]),
      );
}

class DirectorReportsGovernancePage extends StatefulWidget {
  const DirectorReportsGovernancePage({super.key});
  @override
  State<DirectorReportsGovernancePage> createState() =>
      _DirectorReportsGovernancePageState();
}

class _DirectorReportsGovernancePageState
    extends State<DirectorReportsGovernancePage> {
  String branch = 'All campuses';
  String range = 'This month';
  final scheduled = <String>{};
  static const reports = [
    ('Academic performance', 'Exams, subjects, teachers and interventions'),
    (
      'Fee collection & ageing',
      'Categories, classes, defaulters and forecasts'
    ),
    ('Attendance compliance', 'Registers, exceptions and correction audit'),
    ('Admissions conversion', 'Sources, owners, ageing and capacity'),
    ('Transport safety', 'GPS, punctuality, deviations and incidents'),
    ('Decision audit', 'Approvals, delegation, evidence and notes'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Reports & governance')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const _Hero(
              title: 'Board-ready reporting',
              subtitle:
                  'Filtered, attributable and scheduled institutional reports',
              icon: Icons.analytics_rounded),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _selector(
                    'Campus',
                    branch,
                    const ['All campuses', 'Main Campus', 'North Campus'],
                    (v) => setState(() => branch = v!))),
            const SizedBox(width: 8),
            Expanded(
                child: _selector(
                    'Period',
                    range,
                    const ['Today', 'This week', 'This month', 'Academic year'],
                    (v) => setState(() => range = v!)))
          ]),
          const SizedBox(height: 12),
          const _Freshness(
              source: 'Verified school ERP',
              owner: 'Data Office · synced 2 minutes ago'),
          const SizedBox(height: 12),
          ...reports.map((r) => Card(
                  child: ListTile(
                leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEEF3FF),
                    child: Icon(Icons.description_outlined, color: _blue)),
                title: Text(r.$1,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('${r.$2}\n$branch · $range',
                    style: const TextStyle(fontSize: 11.5)),
                trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'schedule') {
                        setState(() => scheduled.add(r.$1));
                      }
                      _done(
                          context,
                          value == 'schedule'
                              ? '${r.$1} scheduled.'
                              : '${r.$1} prepared as ${value.toUpperCase()}.');
                    },
                    itemBuilder: (_) => const [
                          PopupMenuItem(
                              value: 'pdf', child: Text('Download PDF')),
                          PopupMenuItem(
                              value: 'excel', child: Text('Download Excel')),
                          PopupMenuItem(
                              value: 'schedule', child: Text('Schedule report'))
                        ]),
              ))),
          if (scheduled.isNotEmpty)
            Text('${scheduled.length} recurring reports scheduled',
                style: const TextStyle(
                    color: _green, fontWeight: FontWeight.w800)),
        ]),
      );
}

class DirectorCalendarWorkspacePage extends StatefulWidget {
  const DirectorCalendarWorkspacePage({required this.events, super.key});
  final List<LeadershipCalendarEvent> events;
  @override
  State<DirectorCalendarWorkspacePage> createState() =>
      _DirectorCalendarWorkspacePageState();
}

class _DirectorCalendarWorkspacePageState
    extends State<DirectorCalendarWorkspacePage> {
  DateTime selected = DateUtils.dateOnly(DateTime.now());
  String view = 'Day';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Leadership calendar')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          _Hero(
              title: '${widget.events.length} leadership commitments',
              subtitle:
                  '${DateFormat('EEEE · dd MMMM yyyy').format(selected)} · $view view',
              icon: Icons.calendar_month_rounded),
          const SizedBox(height: 12),
          SegmentedButton<String>(segments: const [
            ButtonSegment(value: 'Day', label: Text('Day')),
            ButtonSegment(value: 'Week', label: Text('Week')),
            ButtonSegment(value: 'Month', label: Text('Month'))
          ], selected: {
            view
          }, onSelectionChanged: (v) => setState(() => view = v.first)),
          const SizedBox(height: 10),
          Row(children: [
            IconButton(
                onPressed: () => setState(() =>
                    selected = selected.subtract(const Duration(days: 1))),
                icon: const Icon(Icons.chevron_left_rounded)),
            Expanded(
                child: OutlinedButton.icon(
                    onPressed: () async {
                      final value = await showDatePicker(
                          context: context,
                          initialDate: selected,
                          firstDate: DateTime.now()
                              .subtract(const Duration(days: 730)),
                          lastDate:
                              DateTime.now().add(const Duration(days: 730)));
                      if (value != null) setState(() => selected = value);
                    },
                    icon: const Icon(Icons.event),
                    label: Text(DateFormat('dd MMM yyyy').format(selected)))),
            IconButton(
                onPressed: () => setState(
                    () => selected = selected.add(const Duration(days: 1))),
                icon: const Icon(Icons.chevron_right_rounded))
          ]),
          const SizedBox(height: 10),
          ...widget.events.map((e) => Card(
              child: ListTile(
                  title: Text(e.title,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  subtitle: Text(
                      '${e.time} · ${e.location}\nUpdated by ${e.updatedByName} · ${e.updatedByRole} · ${e.updatedAt}',
                      style: const TextStyle(fontSize: 11.5)),
                  trailing: IconButton(
                      onPressed: () => _done(context,
                          'Participants, attachments and meeting minutes opened.'),
                      icon: const Icon(Icons.chevron_right_rounded)))))
        ]),
      );
}

Widget _selector(String label, String value, List<String> items,
        ValueChanged<String?> changed) =>
    DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            isDense: true),
        items: items
            .map((e) => DropdownMenuItem(
                value: e, child: Text(e, overflow: TextOverflow.ellipsis)))
            .toList(),
        onChanged: changed);

class _Hero extends StatelessWidget {
  const _Hero(
      {required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          gradient: AppLook.gradient(AppLook.gradient(LinearGradient(colors: [_navy, Color(0xFF344C82)]))),
          borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: Colors.white12,
            child: Icon(icon, color: const Color(0xFFFFD36B))),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(subtitle,
              style: const TextStyle(
                  color: Color(0xFFD4DCEC), fontSize: 12, height: 1.35))
        ]))
      ]));
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E9F0)),
          borderRadius: BorderRadius.circular(13)),
      child: Column(children: [
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w900, fontSize: 15)),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: _muted))
      ]));
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, this.color);
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w900)));
}

class _Freshness extends StatelessWidget {
  const _Freshness({required this.source, required this.owner});
  final String source;
  final String owner;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
          color: const Color(0xFFEAF8F3),
          borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.verified_outlined, color: _green, size: 18),
        const SizedBox(width: 8),
        Expanded(
            child: Text('Source: $source\nUpdated by $owner',
                style: const TextStyle(fontSize: 11.5, height: 1.4)))
      ]));
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(
      {required this.title,
      required this.owner,
      required this.deadline,
      required this.evidence,
      required this.action,
      required this.onTap});
  final String title, owner, deadline, evidence, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(evidence,
                style: TextStyle(
                    color: SchoolBrand.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
            Text('Owner: $owner\nDeadline: $deadline',
                style: const TextStyle(
                    fontSize: 11.5, height: 1.4, color: _muted)),
            const SizedBox(height: 8),
            SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: onTap, child: Text(action)))
          ])));
}
