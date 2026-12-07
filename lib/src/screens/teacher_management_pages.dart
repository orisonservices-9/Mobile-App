import 'package:flutter/material.dart';
import '../look.dart';
import '../l10n/strings.dart';
import 'package:intl/intl.dart';

import '../models/teacher_models.dart';
import '../school_brand.dart';

Color get _blue => SchoolBrand.teacherAccent;
const _green = Color(0xFF00A878);
const _muted = Color(0xFF68758A);

class TeacherGradebookPage extends StatefulWidget {
  const TeacherGradebookPage({required this.data, super.key});
  final TeacherSnapshot data;
  @override
  State<TeacherGradebookPage> createState() => _TeacherGradebookPageState();
}

class _TeacherGradebookPageState extends State<TeacherGradebookPage> {
  late String classId = widget.data.classes.first.id;
  String assessment = 'Unit Test III';
  String subject = 'Physics';
  String workflow = 'Draft';
  final internal = <String, int>{};
  final external = <String, int>{};
  final status = <String, String>{};
  List<TeacherStudent> get students =>
      widget.data.students.where((s) => s.classId == classId).toList();
  int total(TeacherStudent s) => status[s.id] == 'Present'
      ? (internal[s.id] ?? 0) + (external[s.id] ?? 0)
      : 0;
  String grade(int value) => value >= 90
      ? 'A+'
      : value >= 80
          ? 'A'
          : value >= 70
              ? 'B+'
              : value >= 60
                  ? 'B'
                  : value >= 40
                      ? 'C'
                      : 'Needs support';

  @override
  void initState() {
    super.initState();
    for (final s in widget.data.students) {
      internal[s.id] = 20;
      external[s.id] = (s.performance - 20).round().clamp(0, 75);
      status[s.id] = 'Present';
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Gradebook & results')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const _Hero(
            icon: Icons.fact_check_rounded,
            eyebrow: 'SECURE ASSESSMENT WORKFLOW',
            title: 'Marks, moderation & publication',
            subtitle:
                'Draft → coordinator moderation → principal approval → parent publication'),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
            initialValue: classId,
            decoration: const InputDecoration(labelText: 'Class'),
            items: widget.data.classes
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.label)))
                .toList(),
            onChanged: (v) => setState(() => classId = v ?? classId)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: DropdownButtonFormField<String>(
                  initialValue: assessment,
                  decoration: const InputDecoration(labelText: 'Assessment'),
                  items: const ['Unit Test III', 'Term I', 'Practical']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => assessment = v ?? assessment))),
          const SizedBox(width: 8),
          Expanded(
              child: DropdownButtonFormField<String>(
                  initialValue: subject,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: const ['Physics', 'Mathematics', 'Science']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setState(() => subject = v ?? subject)))
        ]),
        const SizedBox(height: 12),
        _AuditStrip(
            text:
                '$workflow · Last updated by ${widget.data.profile.name} (Subject Teacher) · ${DateFormat('dd MMM, hh:mm a').format(DateTime.now())}'),
        const SizedBox(height: 12),
        ...students.map((s) => Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(children: [
                  Row(children: [
                    CircleAvatar(child: Text(s.roll)),
                    const SizedBox(width: 9),
                    Expanded(
                        child: Text(s.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800))),
                    SizedBox(
                        width: 118,
                        child: DropdownButtonFormField<String>(
                            initialValue: status[s.id],
                            isDense: true,
                            items: const [
                              'Present',
                              'Absent',
                              'Exempted',
                              'Malpractice'
                            ]
                                .map((v) => DropdownMenuItem(
                                    value: v,
                                    child: Text(v,
                                        style:
                                            const TextStyle(fontSize: 11.5))))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => status[s.id] = v ?? 'Present')))
                  ]),
                  if (status[s.id] == 'Present') ...[
                    const SizedBox(height: 9),
                    Row(children: [
                      Expanded(
                          child: _MarkField(
                              label: 'Internal /25',
                              value: internal[s.id]!,
                              max: 25,
                              onChanged: (v) =>
                                  setState(() => internal[s.id] = v))),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _MarkField(
                              label: 'External /75',
                              value: external[s.id]!,
                              max: 75,
                              onChanged: (v) =>
                                  setState(() => external[s.id] = v))),
                      const SizedBox(width: 9),
                      Text('${total(s)}\n${grade(total(s))}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w900))
                    ])
                  ],
                ])))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => setState(() => workflow = 'Draft saved'),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(tr('Save draft')))),
          const SizedBox(width: 8),
          Expanded(
              child: FilledButton.icon(
                  onPressed: () => setState(
                      () => workflow = 'Submitted for coordinator moderation'),
                  icon: const Icon(Icons.verified_user_outlined),
                  label: Text(tr('Submit'))))
        ]),
        TextButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text(
                        'Gradebook CSV prepared with student, component, status, total and grade columns.'))),
            icon: const Icon(Icons.download_rounded),
            label: const Text('Export CSV / audit report')),
      ]));
}

class _MarkField extends StatelessWidget {
  const _MarkField(
      {required this.label,
      required this.value,
      required this.max,
      required this.onChanged});
  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => TextFormField(
        initialValue: '$value',
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, isDense: true),
        onChanged: (value) =>
            onChanged((int.tryParse(value) ?? 0).clamp(0, max)),
      );
}

class TeacherInterventionsPage extends StatefulWidget {
  const TeacherInterventionsPage({required this.data, super.key});
  final TeacherSnapshot data;
  @override
  State<TeacherInterventionsPage> createState() =>
      _TeacherInterventionsPageState();
}

class _TeacherInterventionsPageState extends State<TeacherInterventionsPage> {
  final opened = <String>{};
  @override
  Widget build(BuildContext context) {
    final risk = widget.data.students.where((s) =>
        s.status == 'Needs support' || s.performance < 65 || s.attendance < 75);
    return _SimpleListPage(
      title: 'Student interventions',
      hero: 'Turn insight into action',
      subtitle: 'Teacher-approved plans with review dates and outcomes',
      icon: Icons.psychology_alt_rounded,
      children: risk
          .map((student) => Card(
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student.name,
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      Text(
                          'Evidence: ${student.performance}% performance · ${student.attendance}% attendance',
                          style: const TextStyle(fontSize: 12, color: _muted)),
                      const SizedBox(height: 8),
                      const Text(
                          'Suggested: concept reteaching, weekly check-in and parent meeting. AI suggestion requires teacher approval.',
                          style: TextStyle(fontSize: 12)),
                      const SizedBox(height: 8),
                      FilledButton(
                          onPressed: () =>
                              setState(() => opened.add(student.id)),
                          child: Text(opened.contains(student.id)
                              ? 'Plan active · Review in 14 days'
                              : 'Approve support plan')),
                    ],
                  ))))
          .toList(),
    );
  }
}

class TeacherHelpDeskPage extends StatefulWidget {
  const TeacherHelpDeskPage({super.key});
  @override
  State<TeacherHelpDeskPage> createState() => _TeacherHelpDeskPageState();
}

class _TeacherHelpDeskPageState extends State<TeacherHelpDeskPage> {
  final tickets = <String>[];
  @override
  Widget build(BuildContext context) => _SimpleListPage(
        title: 'Teacher help desk',
        hero: 'School & Orison support',
        subtitle: 'Ticket ownership, SLA, attachments and escalation',
        icon: Icons.support_agent_rounded,
        children: [
          Row(children: [
            Expanded(
                child:
                    _create('School operations', 'HR, timetable, facilities')),
            const SizedBox(width: 8),
            Expanded(
                child: _create('Orison technical', 'App, data or device issue'))
          ]),
          const SizedBox(height: 12),
          ...tickets.map((ticket) => Card(
              child: ListTile(
                  title: Text(ticket),
                  subtitle: const Text(
                      'Open · Assigned to Support Executive · SLA 4 hours'),
                  trailing: const Chip(label: Text('Escalate'))))),
        ],
      );
  Widget _create(String title, String subtitle) => Card(
          child: InkWell(
        onTap: () =>
            setState(() => tickets.add('$title ticket ${tickets.length + 1}')),
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Icon(Icons.add_circle_outline_rounded, color: _blue),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: _muted)),
            ])),
      ));
}

class TeacherOperationsHubPage extends StatelessWidget {
  const TeacherOperationsHubPage({required this.kind, super.key});
  final String kind;
  @override
  Widget build(BuildContext context) {
    final config = _ops[kind]!;
    return _SimpleListPage(
      title: kind,
      hero: config.$1,
      subtitle: config.$2,
      icon: config.$3,
      children: config.$4
          .map((record) => Card(
                  child: ListTile(
                leading: Icon(record.$3, color: _blue),
                title: Text(record.$1,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                    '${record.$2}\nUpdated by authorised school role · ${DateFormat('dd MMM, hh:mm a').format(DateTime.now())}',
                    style: const TextStyle(fontSize: 11.5)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${record.$1} workflow opened.'))),
              )))
          .toList(),
    );
  }
}

final _ops =
    <String, (String, String, IconData, List<(String, String, IconData)>)>{
  'Classroom diary': (
    'Daily teaching record',
    'Topics, activities, absences, resources and handover notes',
    Icons.auto_stories_rounded,
    [
      (
        'Record today’s lesson',
        'Topics taught, work pending and next-teacher notes',
        Icons.edit_note_rounded
      ),
      (
        'Absent students',
        'Review and notify class teacher',
        Icons.person_off_rounded
      ),
      (
        'Resources used',
        'Worksheet, lab and digital content log',
        Icons.inventory_2_outlined
      )
    ]
  ),
  'Behaviour & discipline': (
    'Student wellbeing records',
    'Positive recognition to restricted serious-incident escalation',
    Icons.volunteer_activism_rounded,
    [
      (
        'Positive recognition',
        'Record achievement and share with parent',
        Icons.stars_rounded
      ),
      (
        'Minor concern',
        'Observation, evidence and parent contact',
        Icons.info_outline_rounded
      ),
      (
        'Serious incident',
        'Restricted coordinator/counsellor workflow',
        Icons.security_rounded
      )
    ]
  ),
  'Resource library': (
    'Approved teaching resources',
    'Worksheets, presentations, question banks and rubrics',
    Icons.folder_copy_rounded,
    [
      (
        'Department worksheets',
        '18 approved · Version controlled',
        Icons.description_outlined
      ),
      (
        'Question bank',
        '126 questions · Physics and Mathematics',
        Icons.quiz_outlined
      ),
      (
        'Upload resource',
        'Coordinator review required before sharing',
        Icons.cloud_upload_outlined
      )
    ]
  ),
  'PTM management': (
    'Parent meeting workspace',
    'Slots, attendance, notes and follow-up plans',
    Icons.groups_2_rounded,
    [
      (
        'Saturday PTM slots',
        '8 assigned · 3 notes pending',
        Icons.event_available_rounded
      ),
      (
        'Meeting notes',
        'Record concern, agreement and follow-up',
        Icons.note_alt_outlined
      ),
      (
        'Schedule follow-up',
        'Controlled parent appointment',
        Icons.calendar_month_rounded
      )
    ]
  ),
  'School duties': (
    'Assigned institutional duties',
    'Invigilation, substitution, bus, assembly and events',
    Icons.assignment_ind_rounded,
    [
      (
        'Unit Test invigilation',
        'Room 204 · 18 Sep · Accept or report conflict',
        Icons.fact_check_outlined
      ),
      (
        'Substitution duty',
        'Class 10-C · Period 3 · Accepted',
        Icons.swap_horiz_rounded
      ),
      ('Assembly duty', 'Friday · Senior School', Icons.campaign_outlined)
    ]
  ),
  'Professional development': (
    'Teacher growth plan',
    'Training, observation, certificates and development goals',
    Icons.workspace_premium_rounded,
    [
      (
        'Inclusive classroom training',
        'Mandatory · Due 30 Sep',
        Icons.school_outlined
      ),
      (
        'Classroom observation',
        'Feedback available from Academic Coordinator',
        Icons.visibility_outlined
      ),
      (
        'Development goal',
        'Improve practical-assessment rubrics',
        Icons.flag_outlined
      )
    ]
  ),
  'Teacher analytics': (
    'Supportive performance insights',
    'Context-aware indicators—not punitive ranking',
    Icons.analytics_rounded,
    [
      (
        'Attendance timeliness',
        '96% submitted before lock time',
        Icons.schedule_rounded
      ),
      (
        'Homework review',
        '84% verified within two school days',
        Icons.rule_folder_outlined
      ),
      ('Syllabus progress', '72% complete · On plan', Icons.timeline_rounded),
      (
        'Intervention outcomes',
        '6 of 9 students improving',
        Icons.trending_up_rounded
      )
    ]
  ),
};

class _SimpleListPage extends StatelessWidget {
  const _SimpleListPage(
      {required this.title,
      required this.hero,
      required this.subtitle,
      required this.icon,
      required this.children});
  final String title, hero, subtitle;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _Hero(
            icon: icon,
            eyebrow: 'TEACHER WORKSPACE',
            title: hero,
            subtitle: subtitle),
        const SizedBox(height: 14),
        ...children
      ]));
}

class _Hero extends StatelessWidget {
  const _Hero(
      {required this.icon,
      required this.eyebrow,
      required this.title,
      required this.subtitle});
  final IconData icon;
  final String eyebrow, title, subtitle;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          gradient: AppLook.gradient(AppLook.gradient(LinearGradient(
              colors: [Color(0xFF10203F), Color(0xFF285EA7)]))),
          borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: Colors.white12,
            child: Icon(icon, color: Colors.white)),
        const SizedBox(width: 11),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(eyebrow,
              style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                  fontWeight: FontWeight.w900)),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900)),
          Text(subtitle,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 11.5, height: 1.35))
        ]))
      ]));
}

class _AuditStrip extends StatelessWidget {
  const _AuditStrip({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: const Color(0xFFEAF8F3),
          borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.verified_user_outlined, color: _green, size: 16),
        const SizedBox(width: 7),
        Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 11.5, height: 1.35)))
      ]));
}
