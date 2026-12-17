import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../look.dart';
import '../l10n/strings.dart';
import 'package:intl/intl.dart';

import '../data/orison_repository.dart';
import '../models/saved_record.dart';
import '../models/teacher_models.dart';
import '../widgets/saved_records.dart';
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
  late String subject = widget.data.classes.first.subject;
  int? maxWritten = 70;
  int? maxPractical = 30;
  final entries = <String, MarkEntry>{};
  MarksSheet? saved;
  bool loading = true;
  bool busy = false;
  bool changed = false;
  int version = 0; // rebuilds the number boxes after another sheet is opened

  OrisonRepository get repo => context.read<OrisonRepository>();
  bool get locked => saved?.submitted ?? false;
  List<TeacherStudent> get students =>
      widget.data.students.where((s) => s.classId == classId).toList();
  List<String> get subjects =>
      {for (final c in widget.data.classes) c.subject}.toList();

  MarksSheet get sheet => MarksSheet(
      classId: classId,
      assessment: assessment,
      subject: subject,
      maxWritten: maxWritten ?? 0,
      maxPractical: maxPractical ?? 0,
      entries: Map.of(entries));

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final key = (classId, assessment, subject);
    MarksSheet? found;
    var failed = false;
    try {
      found = await repo.loadMarksSheet(classId, assessment, subject);
    } catch (_) {
      failed = true;
    }
    if (!mounted || key != (classId, assessment, subject)) return;
    setState(() {
      saved = found;
      entries
        ..clear()
        ..addAll(found?.entries ?? const {});
      maxWritten = found?.maxWritten ?? 70;
      maxPractical = found?.maxPractical ?? 30;
      loading = false;
      changed = false;
      version++;
    });
    if (failed) showNote(context, 'Saved marks could not be opened.');
  }

  /// Opens another sheet. Typed marks that were not saved are kept unless the teacher agrees to leave them.
  Future<void> _open(VoidCallback select) async {
    if (changed) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Leave without saving?'),
          content: const Text('The marks you typed here are not saved yet.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Stay here')),
            FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Leave')),
          ],
        ),
      );
      if (!mounted) return;
      if (leave != true) {
        setState(() => version++); // puts the old choice back in the box
        return;
      }
    }
    setState(() {
      select();
      loading = true;
    });
    await _load();
  }

  void _edit(VoidCallback change) => setState(() {
        change();
        changed = true;
      });

  Future<void> _save({required bool submit}) async {
    if (maxWritten == null || maxPractical == null) {
      return showNote(context, 'Enter the maximum marks.');
    }
    final draft = sheet;
    final problem =
        draft.problemWith(students.map((s) => s.id), complete: submit);
    if (problem != null) return showNote(context, problem);
    if (submit) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Finish these marks?'),
          content: const Text(
              'You cannot change them in the app after this. They stay on this phone until the school server is connected.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Not yet')),
            FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Finish')),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    setState(() => busy = true);
    String message;
    try {
      final result = await repo.saveMarksSheet(
          submit ? draft.copyWith(status: 'Submitted') : draft);
      if (!mounted) return;
      saved = result;
      changed = false;
      message = submit
          ? 'Marks finished and locked on this phone.'
          : 'Draft saved on this phone.';
    } on StateError catch (error) {
      message = error.message;
    } catch (_) {
      message = 'Marks were not saved. Please try again.';
    }
    if (!mounted) return;
    setState(() => busy = false);
    showNote(context, message);
  }

  Future<void> _share() async {
    final s = sheet;
    final className =
        widget.data.classes.firstWhere((c) => c.id == classId).label;
    try {
      final doc = pw.Document()
        ..addPage(pw.MultiPage(
          build: (_) => [
            pw.Text('${pdfText(assessment)} - ${pdfText(subject)}',
                style:
                    pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Text(
                '${pdfText(className)} - ${locked ? 'Finished' : 'Draft, not final'}'),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headers: [
                'Roll',
                'Student',
                'Written /${s.maxWritten}',
                'Practical /${s.maxPractical}',
                'Percent',
                'Grade'
              ],
              data: [
                for (final st in students)
                  () {
                    final e = entries[st.id] ?? const MarkEntry();
                    final p = s.percentFor(st.id);
                    final there = e.status == 'Present';
                    return [
                      st.roll,
                      pdfText(st.name),
                      there ? '${e.written ?? '-'}' : e.status,
                      there ? '${e.practical ?? '-'}' : '-',
                      p == null ? '-' : '${p.toStringAsFixed(0)}%',
                      p == null ? '-' : gradeFor(p),
                    ];
                  }()
              ],
            ),
          ],
        ));
      await Printing.sharePdf(
          bytes: await doc.save(), filename: 'marks_sheet.pdf');
    } catch (_) {
      if (mounted) showNote(context, 'The marks sheet could not be prepared.');
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !changed,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final leave = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: const Text('Leave without saving?'),
            content: const Text('The marks you typed are not saved yet.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(dialog, false),
                  child: const Text('Stay here')),
              FilledButton(
                  onPressed: () => Navigator.pop(dialog, true),
                  child: const Text('Leave')),
            ],
          ),
        );
        if (leave == true) nav.pop();
      },
      child: Scaffold(
          appBar: AppBar(title: const Text('Gradebook & results')),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            const _Hero(
                icon: Icons.fact_check_rounded,
                eyebrow: 'MARKS',
                title: 'Enter marks',
                subtitle:
                    'Save a draft any time. Finish when every mark is in.'),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
                key: ValueKey('class-$version'),
                initialValue: classId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Class'),
                items: widget.data.classes
                    .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.label} · ${c.subject}',
                            overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: busy
                    ? null
                    : (v) {
                        if (v == null || v == classId) return;
                        _open(() {
                          classId = v;
                          subject = widget.data.classes
                              .firstWhere((c) => c.id == v)
                              .subject;
                        });
                      }),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                  child: DropdownButtonFormField<String>(
                      key: ValueKey('assessment-$version'),
                      initialValue: assessment,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Exam'),
                      items: const ['Unit Test III', 'Term I', 'Practical']
                          .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)))
                          .toList(),
                      onChanged: busy
                          ? null
                          : (v) {
                              if (v != null && v != assessment) {
                                _open(() => assessment = v);
                              }
                            })),
              const SizedBox(width: 8),
              Expanded(
                  child: DropdownButtonFormField<String>(
                      key: ValueKey('subject-$version-$subject'),
                      initialValue: subject,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      items: subjects
                          .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)))
                          .toList(),
                      onChanged: busy
                          ? null
                          : (v) {
                              if (v != null && v != subject) {
                                _open(() => subject = v);
                              }
                            }))
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                  child: _MarkField(
                      key: ValueKey('max-w-$version'),
                      label: 'Written: out of',
                      value: maxWritten,
                      max: 1000,
                      enabled: !locked,
                      onChanged: (v) => _edit(() => maxWritten = v))),
              const SizedBox(width: 8),
              Expanded(
                  child: _MarkField(
                      key: ValueKey('max-p-$version'),
                      label: 'Practical: out of',
                      value: maxPractical,
                      max: 1000,
                      enabled: !locked,
                      onChanged: (v) => _edit(() => maxPractical = v))),
            ]),
            const SizedBox(height: 12),
            _AuditStrip(
                text: locked
                    ? 'Finished and locked · ${DateFormat('d MMM, h:mm a').format(saved!.savedAt!)}'
                    : changed
                        ? 'You have marks that are not saved yet.'
                        : saved == null
                            ? 'No marks saved for this exam yet.'
                            : 'Draft saved on this phone · ${DateFormat('d MMM, h:mm a').format(saved!.savedAt!)}'),
            const SizedBox(height: 12),
            if (loading)
              const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()))
            else if (students.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No students in this class yet.')))
            else ...[
              ...students.map(_studentCard),
              const SizedBox(height: 8),
              if (!locked)
                Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: busy ? null : () => _save(submit: false),
                          icon: const Icon(Icons.save_outlined),
                          label: Text(tr('Save draft')))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: FilledButton.icon(
                          onPressed: busy ? null : () => _save(submit: true),
                          icon: const Icon(Icons.lock_outline_rounded),
                          label: const Text('Finish')))
                ]),
              TextButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Share marks sheet (PDF)')),
            ],
          ])));

  Widget _studentCard(TeacherStudent s) {
    final entry = entries[s.id] ?? const MarkEntry();
    final percent = sheet.percentFor(s.id);
    void put({int? Function()? written, int? Function()? practical, String? status}) =>
        _edit(() => entries[s.id] = MarkEntry(
            written: written == null ? entry.written : written(),
            practical: practical == null ? entry.practical : practical(),
            status: status ?? entry.status));
    return Card(
        key: ValueKey('${s.id}-$version'),
        margin: const EdgeInsets.only(bottom: 9),
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Row(children: [
                CircleAvatar(child: Text(s.roll)),
                const SizedBox(width: 9),
                Expanded(
                    child: Text(s.name,
                        style: const TextStyle(fontWeight: FontWeight.w800))),
                SizedBox(
                    width: 124,
                    child: DropdownButtonFormField<String>(
                        initialValue: entry.status,
                        isDense: true,
                        isExpanded: true,
                        items: const [
                          'Present',
                          'Absent',
                          'Exempted',
                          'Malpractice'
                        ]
                            .map((v) => DropdownMenuItem(
                                value: v,
                                child: Text(v,
                                    style: const TextStyle(fontSize: 12))))
                            .toList(),
                        onChanged:
                            locked || busy ? null : (v) => put(status: v)))
              ]),
              if (entry.status == 'Present') ...[
                const SizedBox(height: 9),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if ((maxWritten ?? 0) > 0) ...[
                    Expanded(
                        child: _MarkField(
                            label: 'Written /$maxWritten',
                            value: entry.written,
                            max: maxWritten!,
                            enabled: !locked && !busy,
                            onChanged: (v) => put(written: () => v))),
                    const SizedBox(width: 8),
                  ],
                  if ((maxPractical ?? 0) > 0) ...[
                    Expanded(
                        child: _MarkField(
                            label: 'Practical /$maxPractical',
                            value: entry.practical,
                            max: maxPractical!,
                            enabled: !locked && !busy,
                            onChanged: (v) => put(practical: () => v))),
                    const SizedBox(width: 9),
                  ],
                  SizedBox(
                    width: 46,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                          percent == null
                              ? '–'
                              : '${percent.toStringAsFixed(0)}%\n${gradeFor(percent)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w900)),
                    ),
                  )
                ])
              ],
            ])));
  }
}

/// A number box. It shows what was typed, and says so when the number is too big, instead of quietly changing it.
class _MarkField extends StatelessWidget {
  const _MarkField(
      {required this.label,
      required this.value,
      required this.max,
      required this.enabled,
      required this.onChanged,
      super.key});
  final String label;
  final int? value;
  final int max;
  final bool enabled;
  final ValueChanged<int?> onChanged;
  @override
  Widget build(BuildContext context) => TextFormField(
        initialValue: value?.toString() ?? '',
        enabled: enabled,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        decoration: InputDecoration(
            labelText: label,
            isDense: true,
            errorMaxLines: 2,
            errorText:
                value != null && value! > max ? 'More than $max' : null),
        onChanged: (text) => onChanged(int.tryParse(text)),
      );
}

class TeacherInterventionsPage extends StatefulWidget {
  const TeacherInterventionsPage({required this.data, super.key});
  final TeacherSnapshot data;
  @override
  State<TeacherInterventionsPage> createState() =>
      _TeacherInterventionsPageState();
}

class _TeacherInterventionsPageState extends State<TeacherInterventionsPage>
    with SavedRecordsState {
  @override
  String get recordsArea => 'support_plan';

  Future<void> _plan(TeacherStudent student) async {
    final done = await askAndSaveRecord(context,
        area: recordsArea,
        title: student.name,
        noteLabel: 'What will you do to help?',
        choiceLabel: 'Check again after',
        choices: const ['1 week', '2 weeks', '1 month'],
        button: 'Save plan',
        status: 'Plan');
    if (done != null) await reloadRecords();
  }

  @override
  Widget build(BuildContext context) {
    final risk = widget.data.students.where((s) =>
        s.status == 'Needs support' || s.performance < 65 || s.attendance < 75);
    return _SimpleListPage(
      title: 'Student interventions',
      hero: 'Students who need help',
      subtitle: 'Write a simple plan and when to check again',
      icon: Icons.psychology_alt_rounded,
      children: [
        if (risk.isEmpty)
          const Padding(
              padding: EdgeInsets.all(20),
              child: Text('No student needs a plan right now.')),
        for (final student in risk)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student.name,
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      Text(
                          '${student.performance}% marks · ${student.attendance}% attendance',
                          style: const TextStyle(fontSize: 12, color: _muted)),
                      const SizedBox(height: 8),
                      const Text(
                          'Ideas: teach the topic again, talk once a week, meet the parents.',
                          style: TextStyle(fontSize: 12)),
                      const SizedBox(height: 8),
                      FilledButton(
                          onPressed: () => _plan(student),
                          child: const Text('Write a support plan')),
                    ],
                  ))),
        SavedRecordsList(records: records, heading: 'Support plans'),
      ],
    );
  }
}

class TeacherHelpDeskPage extends StatefulWidget {
  const TeacherHelpDeskPage({super.key});
  @override
  State<TeacherHelpDeskPage> createState() => _TeacherHelpDeskPageState();
}

class _TeacherHelpDeskPageState extends State<TeacherHelpDeskPage>
    with SavedRecordsState {
  @override
  String get recordsArea => 'teacher_help';

  Future<void> _ask(String title, List<String> topics) async {
    final done = await askAndSaveRecord(context,
        area: recordsArea,
        title: title,
        noteLabel: 'What is the problem?',
        choiceLabel: 'About',
        choices: topics,
        status: 'Not sent yet');
    if (done != null) await reloadRecords();
  }

  @override
  Widget build(BuildContext context) => _SimpleListPage(
        title: 'Teacher help desk',
        hero: 'School & Orison support',
        subtitle: 'Write down a problem with school work or the app',
        icon: Icons.support_agent_rounded,
        children: [
          Row(children: [
            Expanded(
                child: _create('School work', 'HR, timetable, rooms',
                    const ['HR', 'Timetable', 'Room or repair', 'Other'])),
            const SizedBox(width: 8),
            Expanded(
                child: _create('The app', 'App, data or phone problem',
                    const ['App not working', 'Wrong data', 'Phone', 'Other']))
          ]),
          const SizedBox(height: 8),
          const Text(
              'For anything urgent, please call or visit the school office.',
              style: TextStyle(fontSize: 12.5, color: _muted)),
          SavedRecordsList(records: records, heading: 'Your notes'),
        ],
      );
  Widget _create(String title, String subtitle, List<String> topics) => Card(
          child: InkWell(
        onTap: () => _ask(title, topics),
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Icon(Icons.add_circle_outline_rounded, color: _blue),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11.5, color: _muted))
            ])),
      ));
}

/// What tapping a line on a teacher tool page asks for. Lines that are not listed here only show information.
const _opsForms = <String, (String, String?, List<String>)>{
  'Positive recognition': ('What did the student do well?', null, []),
  'Minor concern': ('What happened?', null, []),
  'Serious incident': (
    'What happened, where and when? Please also tell the Principal in person.',
    null,
    []
  ),
  'Upload resource': (
    'What is it, and where is the file kept?',
    'Kind',
    ['Worksheet', 'Presentation', 'Question paper', 'Other']
  ),
  'Unit Test invigilation': (
    'Anything the office should know',
    'Your answer',
    ['I can do it', 'I have a clash']
  ),
  'Assembly duty': (
    'Anything the office should know',
    'Your answer',
    ['I can do it', 'I have a clash']
  ),
  'Inclusive classroom training': (
    'Notes',
    'Progress',
    ['Not started', 'Started', 'Finished']
  ),
  'Development goal': (
    'What did you try, and did it help?',
    'Progress',
    ['Not started', 'Started', 'Finished']
  ),
};

class TeacherOperationsHubPage extends StatefulWidget {
  const TeacherOperationsHubPage(
      {required this.kind, this.students = const [], super.key});
  final String kind;

  /// Needed for behaviour notes, so each note names a student.
  final List<TeacherStudent> students;

  @override
  State<TeacherOperationsHubPage> createState() =>
      _TeacherOperationsHubPageState();
}

class _TeacherOperationsHubPageState extends State<TeacherOperationsHubPage>
    with SavedRecordsState {
  @override
  String get recordsArea => 'teacher_${widget.kind}';
  bool get _behaviour => widget.kind == 'Behaviour & discipline';

  Future<void> _write(String title, (String, String?, List<String>) form) async {
    final done = await askAndSaveRecord(context,
        area: recordsArea,
        title: title,
        noteLabel: form.$1,
        choiceLabel: _behaviour ? 'Student' : form.$2,
        choices: _behaviour
            ? [for (final s in widget.students) '${s.name} (roll ${s.roll})']
            : form.$3);
    if (done != null) await reloadRecords();
  }

  @override
  Widget build(BuildContext context) {
    final config = _ops[widget.kind]!;
    return _SimpleListPage(
      title: widget.kind,
      hero: config.$1,
      subtitle: config.$2,
      icon: config.$3,
      children: [
        for (final record in config.$4)
          Card(
              child: ListTile(
            leading: Icon(record.$3, color: _blue),
            title: Text(record.$1,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle:
                Text(record.$2, style: const TextStyle(fontSize: 11.5)),
            trailing: _opsForms.containsKey(record.$1)
                ? const Icon(Icons.edit_note_rounded)
                : null,
            onTap: _opsForms.containsKey(record.$1)
                ? () => _write(record.$1, _opsForms[record.$1]!)
                : null,
          )),
        SavedRecordsList(records: records, heading: 'Your notes'),
      ],
    );
  }
}

final _ops =
    <String, (String, String, IconData, List<(String, String, IconData)>)>{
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
