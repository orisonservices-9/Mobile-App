import 'package:file_picker/file_picker.dart';
import '../look.dart';
import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../data/orison_repository.dart';
import '../models/connected_models.dart';
import '../models/models.dart';
import '../models/teacher_models.dart';
import '../services/offline_service.dart';

/// Screens that complete a workflow started by another role:
///   Parent leave request  -> Teacher approves       (TeacherStudentLeavePage)
///   Parent help ticket    -> Staff replies          (StaffHelpDeskInboxPage)
///   Parent pick-up list   -> Gate verifies          (GatePickupVerificationPage)
///   Teacher class diary   -> Parent reads           (TeacherClassDiaryPage / ParentClassDiaryPage)
///   Teacher PTM slots     -> Parent books           (TeacherPtmSlotsPage / ParentPtmBookingPage)
///   Parent homework proof -> Teacher checks         (TeacherHomeworkReviewPage → parent sees verdict)
///   Parent ↔ school chat  -> Either side replies    (TeacherParentMessagesPage / ParentConversationList)
///   Parent payment proof  -> Accounts office checks (ParentPaymentProofSection; website Payment proofs)
/// Every action also posts a notice to the parent's notification feed.

const _ink = Color(0xFF172033);
const _muted = Color(0xFF68758A);
const _line = Color(0xFFE5E9F0);
const _green = Color(0xFF00A878);
const _amber = Color(0xFFD97706);
const _red = Color(0xFFDC2626);

OrisonRepository _repo(BuildContext context) =>
    context.read<OrisonRepository>();

String _date(DateTime d) => DateFormat('EEE, d MMM').format(d);
String _time(DateTime d) => DateFormat('h:mm a').format(d);

void _toast(BuildContext context, String message) => ScaffoldMessenger.of(
    context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));

/// Shared scaffold: title, pull-to-refresh list, friendly empty state.
class _WorkflowPage<T> extends StatefulWidget {
  const _WorkflowPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.load,
    required this.itemBuilder,
    required this.emptyTitle,
    this.emptyText = '',
    this.header,
    this.floatingAction,
    this.reloadSignal,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Future<List<T>> Function(OrisonRepository repo) load;
  final Widget Function(BuildContext context, T item, VoidCallback reload)
      itemBuilder;
  final String emptyTitle;
  final String emptyText;
  final Widget? header;
  final Widget Function(BuildContext context, VoidCallback reload)?
      floatingAction;
  final ValueNotifier<int>? reloadSignal;

  @override
  State<_WorkflowPage<T>> createState() => _WorkflowPageState<T>();
}

class _WorkflowPageState<T> extends State<_WorkflowPage<T>> {
  late Future<List<T>> future;

  @override
  void initState() {
    super.initState();
    future = widget.load(_repo(context));
    widget.reloadSignal?.addListener(reload);
  }

  @override
  void dispose() {
    widget.reloadSignal?.removeListener(reload);
    super.dispose();
  }

  void reload() {
    if (!mounted) return;
    setState(() => future = widget.load(_repo(context)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        floatingActionButton: widget.floatingAction?.call(context, reload),
        body: RefreshIndicator(
          onRefresh: () async {
            reload();
            await future;
          },
          child: FutureBuilder<List<T>>(
            future: future,
            builder: (context, snapshot) {
              final items = snapshot.data ?? <T>[];
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                children: [
                  _Intro(
                      title: widget.title,
                      subtitle: widget.subtitle,
                      icon: widget.icon),
                  if (widget.header != null) ...[
                    const SizedBox(height: 14),
                    widget.header!
                  ],
                  const SizedBox(height: 14),
                  if (snapshot.connectionState != ConnectionState.done)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (snapshot.hasError)
                    _Empty(
                        icon: Icons.cloud_off_rounded,
                        title: tr('Could not load'),
                        text: 'Pull down to try again.')
                  else if (items.isEmpty)
                    _Empty(
                        icon: widget.icon,
                        title: widget.emptyTitle,
                        text: widget.emptyText)
                  else
                    ...items.map(
                        (item) => widget.itemBuilder(context, item, reload)),
                ],
              );
            },
          ),
        ),
      );
}

class _Intro extends StatelessWidget {
  const _Intro(
      {required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppLook.gradient(AppLook.gradient(LinearGradient(
              colors: [Color(0xFF1F2A5C), Color(0xFF3157C8)]))),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: Colors.white),
          ),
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
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: .8),
                      fontSize: 13,
                      height: 1.35)),
            ]),
          ),
        ]),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, this.text = ''});
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(children: [
          Icon(icon, size: 44, color: _muted),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: _ink)),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(text,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 14, color: _muted, height: 1.4)),
          ],
        ]),
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _line),
        ),
        child: child,
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);
  final String status;

  Color get color => switch (status) {
        'Approved' ||
        'Resolved' ||
        'Released' ||
        'Booked' ||
        'Active' ||
        'Paid' ||
        'On time' ||
        'In school' ||
        'Arrived' ||
        'Left' ||
        'Closed' =>
          _green,
        'Rejected' || 'Refused' || 'Late' || 'Absent' => _red,
        _ => _amber,
      };

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(30)),
        child: Text(status,
            style: TextStyle(
                fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
      );
}

Future<String?> _askText(BuildContext context,
    {required String title, required String label, String initial = ''}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(labelText: label),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Cancel'))),
        FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: Text(tr('Send'))),
      ],
    ),
  );
}

/* ======================= Teacher: student leave ======================= */
Future<void> _decideLeave(
    BuildContext context, String id, String decision, String note) async {
  String message;
  try {
    await _repo(context).decideStudentLeave(id, decision, note: note);
    message = 'Leave ${decision.toLowerCase()} · parent notified';
  } on StateError catch (error) {
    message = error.message;
  } catch (_) {
    message = 'Could not save. Please try again.';
  }
  if (context.mounted) _toast(context, message);
}

class TeacherStudentLeavePage extends StatelessWidget {
  const TeacherStudentLeavePage({super.key});

  @override
  Widget build(BuildContext context) => _WorkflowPage<LeaveRequest>(
        title: tr('Student leave requests'),
        subtitle:
            'Approve or reject leave applied by parents. Approved days show as "Leave" in attendance.',
        icon: Icons.event_busy_rounded,
        emptyTitle: 'No leave requests',
        emptyText:
            'Requests that parents submit from the Parent app appear here.',
        load: (repo) => repo.loadStudentLeaveRequests(),
        itemBuilder: (context, item, reload) {
          final pending =
              item.status == 'Pending' || item.status == 'Submitted';
          return _Card(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text('${item.type} · ${item.daysLabel}',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _ink)),
                ),
                _StatusPill(item.status),
              ]),
              const SizedBox(height: 4),
              Text(
                  '${_date(item.from)} – ${_date(item.to)} · applied ${_date(item.appliedOn)}',
                  style: const TextStyle(fontSize: 13, color: _muted)),
              const SizedBox(height: 8),
              Text(item.description,
                  style: const TextStyle(fontSize: 14, height: 1.4)),
              if (item.reviewNote.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text('Reason: ${item.reviewNote}',
                    style: const TextStyle(fontSize: 13, color: _muted)),
              ],
              if (item.attachmentName != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.attach_file_rounded,
                      size: 16, color: _muted),
                  const SizedBox(width: 4),
                  Expanded(
                      child: Text(item.attachmentName!,
                          style: const TextStyle(fontSize: 13, color: _muted))),
                ]),
              ],
              if (pending) ...[
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          foregroundColor: _red,
                          minimumSize: const Size.fromHeight(46)),
                      onPressed: () async {
                        final note = await _askText(context,
                            title: 'Reject this leave?',
                            label: 'Reason (the parent will see this)');
                        if (note == null || !context.mounted) return;
                        if (note.trim().isEmpty) {
                          _toast(context, 'Write why the leave is rejected.');
                          return;
                        }
                        await _decideLeave(context, item.id, 'Rejected', note);
                        reload();
                      },
                      child: Text(tr('Reject')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: _green,
                          minimumSize: const Size.fromHeight(46)),
                      onPressed: () async {
                        await _decideLeave(context, item.id, 'Approved', '');
                        reload();
                      },
                      child: Text(tr('Approve')),
                    ),
                  ),
                ]),
              ],
            ]),
          );
        },
      );
}

/* ======================= Staff: help-desk inbox ======================= */
class StaffHelpDeskInboxPage extends StatelessWidget {
  const StaffHelpDeskInboxPage({super.key});

  @override
  Widget build(BuildContext context) => _WorkflowPage<HelpRequest>(
        title: tr('Parent help desk'),
        subtitle:
            'Callback requests and questions raised by parents. Reply to resolve — the parent is notified.',
        icon: Icons.support_agent_rounded,
        emptyTitle: 'Inbox is clear',
        emptyText: 'New parent tickets appear here.',
        load: (repo) => repo.loadHelpDeskInbox(),
        itemBuilder: (context, item, reload) {
          final repo = _repo(context);
          final reply =
              repo is DemoOrisonRepository ? repo.helpReplyFor(item.id) : null;
          return _Card(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(item.category,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _ink)),
                ),
                _StatusPill(item.status),
              ]),
              const SizedBox(height: 4),
              Text(
                  '${item.parentName ?? 'Parent'} · ${item.studentName ?? ''} · ${item.kind}'
                  '${item.preferredTime == null ? '' : ' · ${item.preferredTime}'}',
                  style: const TextStyle(fontSize: 13, color: _muted)),
              const SizedBox(height: 8),
              Text(item.description,
                  style: const TextStyle(fontSize: 14, height: 1.4)),
              if (reply != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: _green.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text('Reply: $reply',
                      style: const TextStyle(fontSize: 13.5, height: 1.4)),
                ),
              ],
              if (item.status != 'Resolved') ...[
                const SizedBox(height: 12),
                Row(children: [
                  if (item.mobile != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46)),
                        onPressed: () => _toast(context,
                            'Call ${item.parentName ?? 'parent'} on +91 ${item.mobile}'),
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: Text(tr('Call')),
                      ),
                    ),
                  if (item.mobile != null) const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(46)),
                      onPressed: () async {
                        final text = await _askText(context,
                            title: 'Reply to ${item.parentName ?? 'parent'}',
                            label: tr('Your reply'));
                        if (text == null || text.isEmpty || !context.mounted) {
                          return;
                        }
                        await _repo(context).replyToHelpRequest(item.id, text);
                        if (context.mounted) {
                          _toast(context, 'Reply sent · ticket resolved');
                        }
                        reload();
                      },
                      icon: const Icon(Icons.reply_rounded, size: 18),
                      label: Text(tr('Reply & resolve')),
                    ),
                  ),
                ]),
              ],
            ]),
          );
        },
      );
}

/* ===================== Gate: pick-up verification ===================== */
class GatePickupVerificationPage extends StatefulWidget {
  const GatePickupVerificationPage({required this.verifierName, super.key});
  final String verifierName;

  @override
  State<GatePickupVerificationPage> createState() =>
      _GatePickupVerificationPageState();
}

class _GatePickupVerificationPageState
    extends State<GatePickupVerificationPage> {
  final logsChanged = ValueNotifier<int>(0);

  @override
  void dispose() {
    logsChanged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _WorkflowPage<AuthorizedPickupPerson>(
        title: tr('Pick-up verification'),
        subtitle:
            'Only release a child to a person on the parent\'s authorised list. Every check is logged and the parent is notified.',
        icon: Icons.verified_user_rounded,
        emptyTitle: 'No authorised people',
        emptyText: 'Parents add authorised pick-up people in the Parent app.',
        load: (repo) => repo.loadAuthorizedPickups(),
        reloadSignal: logsChanged,
        header: _GateLogSummary(signal: logsChanged),
        itemBuilder: (context, person, reload) {
          final expired = person.validUntil.isBefore(DateTime.now());
          final active = person.status == 'Active' && !expired;
          return _Card(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor:
                      (active ? _green : _red).withValues(alpha: .12),
                  child: Text(person.name.substring(0, 1),
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: active ? _green : _red)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(person.name,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _ink)),
                        Text(
                            '${person.relation} · valid until ${_date(person.validUntil)}',
                            style:
                                const TextStyle(fontSize: 13, color: _muted)),
                      ]),
                ),
                _StatusPill(expired ? 'Expired' : person.status),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: _red,
                        minimumSize: const Size.fromHeight(46)),
                    onPressed: () => _verify(context, person, 'Refused'),
                    child: Text(tr('Refuse')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: _green,
                        minimumSize: const Size.fromHeight(46)),
                    onPressed: active
                        ? () => _verify(context, person, 'Released')
                        : null,
                    child: Text(tr('Verify & release')),
                  ),
                ),
              ]),
            ]),
          );
        },
      );

  Future<void> _verify(BuildContext context, AuthorizedPickupPerson person,
      String outcome) async {
    await _repo(context).verifyPickup(
        personId: person.id, outcome: outcome, verifiedBy: widget.verifierName);
    logsChanged.value++;
    if (context.mounted) {
      _toast(
          context,
          outcome == 'Released'
              ? 'Released to ${person.name} · parent notified'
              : 'Pick-up refused · parent alerted');
    }
  }
}

class _GateLogSummary extends StatelessWidget {
  const _GateLogSummary({required this.signal});
  final ValueNotifier<int> signal;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: signal,
        builder: (context, _, __) => FutureBuilder<List<GateLog>>(
          future: _repo(context).loadGateLogs(),
          builder: (context, snapshot) {
            final logs = snapshot.data ?? const <GateLog>[];
            if (logs.isEmpty) return const SizedBox.shrink();
            return _Card(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Today\'s gate log',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _ink)),
                    const SizedBox(height: 8),
                    ...logs.take(5).map((log) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(children: [
                            Icon(
                                log.outcome == 'Released'
                                    ? Icons.check_circle_rounded
                                    : Icons.block_rounded,
                                size: 18,
                                color:
                                    log.outcome == 'Released' ? _green : _red),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                  '${_time(log.at)} · ${log.studentName} → ${log.personName} (${log.outcome})',
                                  style: const TextStyle(fontSize: 13.5)),
                            ),
                          ]),
                        )),
                  ]),
            );
          },
        ),
      );
}

/* ============================ Class diary ============================= */
String _classLabelOf(TeacherClass c) {
  final name = c.className.trim();
  final section = c.section.trim();
  final cls = name.toLowerCase().startsWith('class') ? name : 'Class $name';
  if (section.isEmpty) return cls;
  return '$cls · ${section.toLowerCase().startsWith('section') ? section : 'Section $section'}';
}

String _dayLabel(DateTime d) {
  final today = DateTime.now();
  final a = DateTime(d.year, d.month, d.day);
  final b = DateTime(today.year, today.month, today.day);
  final diff = b.difference(a).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return _date(d);
}

class TeacherClassDiaryPage extends StatefulWidget {
  const TeacherClassDiaryPage(
      {required this.teacherName, this.classes = const [], super.key});
  final String teacherName;
  final List<TeacherClass> classes;

  @override
  State<TeacherClassDiaryPage> createState() => _TeacherClassDiaryPageState();
}

class _TeacherClassDiaryPageState extends State<TeacherClassDiaryPage> {
  final changed = ValueNotifier<int>(0);
  String? classFilter;

  /// Bumped after each post so the list starts a fresh load (the new entry shows at the top).
  int version = 0;

  @override
  void dispose() {
    changed.dispose();
    super.dispose();
  }

  Future<void> _write(BuildContext context) async {
    final draft = await showModalBottomSheet<_DiaryDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _DiaryForm(classes: widget.classes),
    );
    if (draft == null || !context.mounted) return;
    if (OfflineService.isOffline) {
      await OfflineService.instance.queueDiary(
          draft.subject, draft.taught, widget.teacherName,
          classLabel: draft.classLabel,
          forDate: draft.date,
          homework: draft.homework,
          parentNote: draft.parentNote);
      if (context.mounted) {
        _toast(context, 'Saved offline. It will be sent when you are back online.');
      }
      return;
    }
    await _repo(context).postClassDiary(
        subject: draft.subject,
        text: draft.taught,
        postedBy: widget.teacherName,
        classLabel: draft.classLabel,
        forDate: draft.date,
        homework: draft.homework,
        parentNote: draft.parentNote);
    if (mounted) setState(() => version++);
    changed.value++;
    if (context.mounted) {
      _toast(context, 'Shared with parents of ${draft.classLabel}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.classes.map(_classLabelOf).toSet().toList();
    return _WorkflowPage<DiaryEntry>(
      key: ValueKey('$classFilter#$version'),
      title: tr('Class diary'),
      subtitle:
          'What you taught, what to do at home, and a note for parents. Parents read it in the Parent app.',
      icon: Icons.menu_book_rounded,
      emptyTitle: 'No diary entries yet',
      emptyText: 'Tap "Write diary" after a class to share it with parents.',
      load: (repo) async {
        final all = await repo.loadClassDiary();
        return classFilter == null
            ? all
            : all.where((e) => e.classLabel == classFilter).toList();
      },
      reloadSignal: changed,
      header: labels.length < 2
          ? null
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                      label: const Text('All classes'),
                      selected: classFilter == null,
                      onSelected: (_) => setState(() => classFilter = null)),
                ),
                ...labels.map((l) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                          label: Text(l),
                          selected: classFilter == l,
                          onSelected: (_) => setState(() => classFilter = l)),
                    )),
              ]),
            ),
      itemBuilder: (context, entry, _) =>
          _DiaryCard(entry: entry, forTeacher: true),
      floatingAction: (context, reload) => FloatingActionButton.extended(
        onPressed: () => _write(context),
        icon: const Icon(Icons.edit_note_rounded),
        label: Text(tr('Write diary')),
      ),
    );
  }
}

class _DiaryDraft {
  const _DiaryDraft(
      {required this.classLabel,
      required this.subject,
      required this.date,
      required this.taught,
      required this.homework,
      required this.parentNote});
  final String classLabel;
  final String subject;
  final DateTime date;
  final String taught;
  final String homework;
  final String parentNote;
}

class _DiaryForm extends StatefulWidget {
  const _DiaryForm({required this.classes});
  final List<TeacherClass> classes;

  @override
  State<_DiaryForm> createState() => _DiaryFormState();
}

class _DiaryFormState extends State<_DiaryForm> {
  int classIndex = 0;
  String? subject;
  DateTime date = DateTime.now();
  final classText = TextEditingController();
  final subjectText = TextEditingController();
  final taught = TextEditingController();
  final homework = TextEditingController();
  final note = TextEditingController();
  String? error;

  bool get hasClasses => widget.classes.isNotEmpty;
  List<String> get subjects =>
      hasClasses ? widget.classes[classIndex].subjects : const [];

  @override
  void initState() {
    super.initState();
    if (subjects.isNotEmpty) subject = subjects.first;
  }

  @override
  void dispose() {
    for (final c in [classText, subjectText, taught, homework, note]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _box(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12))),
        isDense: true,
      );

  void _submit() {
    final classLabel =
        hasClasses ? _classLabelOf(widget.classes[classIndex]) : classText.text.trim();
    final subj = (subjects.isNotEmpty ? subject : subjectText.text.trim()) ?? '';
    if (classLabel.isEmpty || subj.isEmpty) {
      setState(() => error = 'Choose the class and subject.');
      return;
    }
    if (taught.text.trim().length < 5) {
      setState(() => error = 'Write what was taught (a line is enough).');
      return;
    }
    Navigator.of(context).pop(_DiaryDraft(
        classLabel: classLabel,
        subject: subj,
        date: date,
        taught: taught.text.trim(),
        homework: homework.text.trim(),
        parentNote: note.text.trim()));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Write class diary',
                    style: TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800, color: _ink)),
                const SizedBox(height: 4),
                const Text('Parents of this class see it in the Parent app.',
                    style: TextStyle(fontSize: 13.5, color: _muted)),
                const SizedBox(height: 16),
                if (hasClasses)
                  DropdownButtonFormField<int>(
                    initialValue: classIndex,
                    isExpanded: true,
                    decoration: _box('Class'),
                    items: [
                      for (var i = 0; i < widget.classes.length; i++)
                        DropdownMenuItem(
                            value: i,
                            child: Text(_classLabelOf(widget.classes[i]),
                                overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => setState(() {
                      classIndex = v ?? 0;
                      subject = subjects.isNotEmpty ? subjects.first : null;
                    }),
                  )
                else
                  TextField(controller: classText, decoration: _box('Class', hint: 'e.g. Class 6 · Section A')),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: subjects.isNotEmpty
                        ? DropdownButtonFormField<String>(
                            key: ValueKey(classIndex),
                            initialValue: subject,
                            isExpanded: true,
                            decoration: _box('Subject'),
                            items: subjects
                                .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) => setState(() => subject = v),
                          )
                        : TextField(controller: subjectText, decoration: _box('Subject')),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: now.subtract(const Duration(days: 14)),
                          lastDate: now);
                      if (picked != null) setState(() => date = picked);
                    },
                    icon: const Icon(Icons.event_rounded, size: 18),
                    label: Text(_dayLabel(date)),
                  ),
                ]),
                const SizedBox(height: 12),
                TextField(
                    controller: taught,
                    minLines: 2,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _box('What was taught today',
                        hint: 'e.g. Chapter 7 Fractions, examples 1–4')),
                const SizedBox(height: 12),
                TextField(
                    controller: homework,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _box('At home: revise / homework (optional)',
                        hint: 'e.g. Exercise 7.2, questions 1–5')),
                const SizedBox(height: 12),
                TextField(
                    controller: note,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _box('Note for parents (optional)',
                        hint: 'e.g. Class test on Friday')),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!, style: const TextStyle(color: _red, fontSize: 13.5)),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  onPressed: _submit,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Share with parents'),
                ),
              ]),
        ),
      );
}

class ParentClassDiaryPage extends StatelessWidget {
  const ParentClassDiaryPage({super.key});

  @override
  Widget build(BuildContext context) => _WorkflowPage<DiaryEntry>(
        title: tr('Class diary'),
        subtitle:
            'What your child\'s teachers covered each day, what to do at home, and notes for you.',
        icon: Icons.menu_book_rounded,
        emptyTitle: 'No diary notes yet',
        emptyText: 'Teachers\' daily notes will appear here.',
        load: (repo) => repo.loadClassDiary(),
        itemBuilder: (context, entry, _) => _DiaryCard(entry: entry),
      );
}

class _DiaryCard extends StatelessWidget {
  const _DiaryCard({required this.entry, this.forTeacher = false});
  final DiaryEntry entry;
  final bool forTeacher;

  Widget _box(IconData icon, String title, String text, Color tint) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: tint.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: tint.withValues(alpha: 0.25))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: tint),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(TextSpan(children: [
              TextSpan(
                  text: '$title  ',
                  style: TextStyle(fontWeight: FontWeight.w800, color: tint)),
              TextSpan(text: text, style: const TextStyle(color: _ink)),
            ]), style: const TextStyle(fontSize: 14, height: 1.4)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(entry.subject,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800, color: _ink)),
            ),
            Text(_dayLabel(entry.day),
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: _muted)),
          ]),
          const SizedBox(height: 2),
          Text(forTeacher ? entry.classLabel : '${entry.postedBy} · ${entry.classLabel}',
              style: const TextStyle(fontSize: 12.5, color: _muted)),
          const SizedBox(height: 8),
          Text(entry.text, style: const TextStyle(fontSize: 14.5, height: 1.45, color: _ink)),
          if (entry.homework.isNotEmpty)
            _box(Icons.home_work_rounded, 'At home', entry.homework, _green),
          if (entry.parentNote.isNotEmpty)
            _box(Icons.campaign_rounded, 'Note for parents', entry.parentNote, _amber),
        ]),
      );
}

/* ========================= Parent–teacher meetings ==================== */
class TeacherPtmSlotsPage extends StatefulWidget {
  const TeacherPtmSlotsPage({required this.teacherName, super.key});
  final String teacherName;

  @override
  State<TeacherPtmSlotsPage> createState() => _TeacherPtmSlotsPageState();
}

class _TeacherPtmSlotsPageState extends State<TeacherPtmSlotsPage> {
  final changed = ValueNotifier<int>(0);

  @override
  void dispose() {
    changed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _WorkflowPage<PtmSlot>(
        title: tr('PTM slots'),
        subtitle:
            'Publish meeting slots. Parents book them in the app and you see who is coming.',
        icon: Icons.groups_rounded,
        emptyTitle: 'No slots published',
        load: (repo) => repo.loadPtmSlots(),
        reloadSignal: changed,
        itemBuilder: (context, slot, _) => _Card(
          child: Row(children: [
            const Icon(Icons.schedule_rounded, color: _muted),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_date(slot.start)} · ${_time(slot.start)}',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _ink)),
                    Text(
                        slot.isBooked
                            ? '${slot.bookedBy} · parent of ${slot.studentName}'
                            : 'Open for booking',
                        style: const TextStyle(fontSize: 13, color: _muted)),
                  ]),
            ),
            _StatusPill(slot.isBooked ? 'Booked' : 'Open'),
          ]),
        ),
        floatingAction: (context, reload) => FloatingActionButton.extended(
          onPressed: () async {
            final now = DateTime.now();
            final day = await showDatePicker(
                context: context,
                initialDate: now.add(const Duration(days: 1)),
                firstDate: now,
                lastDate: now.add(const Duration(days: 60)));
            if (day == null || !context.mounted) return;
            final time = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 9, minute: 0));
            if (time == null || !context.mounted) return;
            await _repo(context).createPtmSlot(
                start: DateTime(
                    day.year, day.month, day.day, time.hour, time.minute),
                teacherName: widget.teacherName,
                subject: 'Class teacher');
            changed.value++;
            if (context.mounted) _toast(context, 'Slot published to parents');
          },
          icon: const Icon(Icons.add_rounded),
          label: Text(tr('Add slot')),
        ),
      );
}

class ParentPtmBookingPage extends StatelessWidget {
  const ParentPtmBookingPage(
      {required this.parentName, required this.studentName, super.key});
  final String parentName;
  final String studentName;

  @override
  Widget build(BuildContext context) => _WorkflowPage<PtmSlot>(
        title: tr('Book a PTM slot'),
        subtitle:
            'Pick a time to meet $studentName\'s teachers. You will get a reminder before the meeting.',
        icon: Icons.groups_rounded,
        emptyTitle: 'No slots available yet',
        emptyText: 'Teachers will publish meeting slots before the PTM.',
        load: (repo) => repo.loadPtmSlots(),
        itemBuilder: (context, slot, reload) {
          final mine = slot.bookedBy == parentName;
          return _Card(
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_date(slot.start)} · ${_time(slot.start)}',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: _ink)),
                      Text('${slot.teacherName} · ${slot.subject}',
                          style: const TextStyle(fontSize: 13, color: _muted)),
                    ]),
              ),
              if (mine)
                const _StatusPill('Booked')
              else if (slot.isBooked)
                Text(tr('Taken'), style: TextStyle(fontSize: 13, color: _muted))
              else
                FilledButton(
                  style:
                      FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                  onPressed: () async {
                    try {
                      await _repo(context).bookPtmSlot(
                          slotId: slot.id,
                          parentName: parentName,
                          studentName: studentName);
                      if (context.mounted) {
                        _toast(context, 'Slot booked for ${_time(slot.start)}');
                      }
                    } catch (error) {
                      if (context.mounted) {
                        _toast(context,
                            error.toString().replaceFirst('Bad state: ', ''));
                      }
                    }
                    reload();
                  },
                  child: Text(tr('Book')),
                ),
            ]),
          );
        },
      );
}

/* ============ Teacher: check homework (parent proof → verdict → parent) ============ */
class TeacherHomeworkReviewPage extends StatelessWidget {
  const TeacherHomeworkReviewPage({super.key});

  @override
  Widget build(BuildContext context) => _WorkflowPage<ReviewableHomework>(
        title: tr('Homework review'),
        subtitle:
            'See who handed in, open the parent\'s photo, then mark Verified, Needs correction or Exempted. Parents see your verdict.',
        icon: Icons.rule_folder_rounded,
        emptyTitle: 'No homework to check',
        emptyText: 'Homework you assign appears here.',
        load: (repo) => repo.loadReviewableHomework(),
        itemBuilder: (context, item, reload) => InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () async {
            await Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => HomeworkRegisterPage(homework: item)));
            reload();
          },
          child: _Card(
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item.subject} · ${item.classLabel}',
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF3157C8))),
                      const SizedBox(height: 3),
                      Text(item.title,
                          style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: _ink)),
                      const SizedBox(height: 3),
                      Text('Due ${_date(item.dueDate)}',
                          style: const TextStyle(fontSize: 13, color: _muted)),
                    ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: _muted),
            ]),
          ),
        ),
      );
}

class HomeworkRegisterPage extends StatefulWidget {
  const HomeworkRegisterPage({required this.homework, super.key});
  final ReviewableHomework homework;
  @override
  State<HomeworkRegisterPage> createState() => _HomeworkRegisterPageState();
}

class _HomeworkRegisterPageState extends State<HomeworkRegisterPage> {
  late Future<List<HomeworkReviewRow>> _future;
  String _filter = 'To check';

  @override
  void initState() {
    super.initState();
    _future = _repo(context).loadHomeworkRegister(widget.homework.id);
  }

  void _reload() => setState(
      () => _future = _repo(context).loadHomeworkRegister(widget.homework.id));

  bool _matches(HomeworkReviewRow r) => switch (_filter) {
        'To check' => r.status == 'Submitted',
        'Not handed in' => r.status == 'Pending' || r.status == 'Overdue',
        'Checked' => const {'Verified', 'Needs correction', 'Exempted'}
            .contains(r.status),
        _ => true,
      };

  Color _color(String status) => switch (status) {
        'Verified' => _green,
        'Needs correction' || 'Overdue' => _red,
        'Submitted' => const Color(0xFF3157C8),
        'Exempted' => _muted,
        _ => _amber,
      };

  Future<void> _decide(HomeworkReviewRow row, String status) async {
    String feedback = '';
    if (status != 'Verified') {
      final text = await _askText(context,
          title: status == 'Needs correction'
              ? 'What should ${row.studentName} correct?'
              : 'Why is ${row.studentName} exempted?',
          label: 'Note for the parent');
      if (text == null || !mounted) return;
      if (status == 'Needs correction' && text.isEmpty) {
        _toast(context, 'Tell the parent what to correct.');
        return;
      }
      feedback = text;
    }
    try {
      await _repo(context).reviewHomework(
          homeworkId: widget.homework.id,
          studentId: row.studentId,
          status: status,
          feedback: feedback);
      if (!mounted) return;
      _toast(context, '${row.studentName}: $status · parent notified');
      _reload();
    } catch (e) {
      if (mounted) _toast(context, 'Could not save. Please try again.');
    }
  }

  Future<void> _verifyAll(List<HomeworkReviewRow> rows) async {
    final toCheck = rows.where((r) => r.status == 'Submitted').toList();
    if (toCheck.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Verify all handed-in work?'),
        content: Text('${toCheck.length} students will be marked Verified.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: Text(tr('Cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Verify all')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final repo = _repo(context);
    for (final r in toCheck) {
      await repo.reviewHomework(
          homeworkId: widget.homework.id,
          studentId: r.studentId,
          status: 'Verified');
    }
    if (!mounted) return;
    _toast(context, '${toCheck.length} marked Verified');
    _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.homework.title)),
        body: FutureBuilder<List<HomeworkReviewRow>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final rows = snapshot.data ?? const <HomeworkReviewRow>[];
            int count(bool Function(HomeworkReviewRow) test) =>
                rows.where(test).length;
            final toCheck = count((r) => r.status == 'Submitted');
            final missing =
                count((r) => r.status == 'Pending' || r.status == 'Overdue');
            final checked = rows.length - toCheck - missing;
            final shown = rows.where(_matches).toList();
            return RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                children: [
                  Text(
                      '${widget.homework.subject} · ${widget.homework.classLabel} · due ${_date(widget.homework.dueDate)}',
                      style: const TextStyle(color: _muted, fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(children: [
                    _Count('To check', toCheck, const Color(0xFF3157C8)),
                    _Count('Not handed in', missing, _amber),
                    _Count('Checked', checked, _green),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    for (final f in const [
                      'To check',
                      'Not handed in',
                      'Checked',
                      'All'
                    ])
                      ChoiceChip(
                          label: Text(f),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f)),
                  ]),
                  if (_filter == 'To check' && toCheck > 1) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                          onPressed: () => _verifyAll(rows),
                          icon: const Icon(Icons.done_all_rounded),
                          label: Text('Verify all $toCheck')),
                    ),
                  ],
                  const SizedBox(height: 8),
                  if (shown.isEmpty)
                    const _Empty(
                        icon: Icons.task_alt_rounded,
                        title: 'Nothing in this list')
                  else
                    ...shown.map((r) => _Card(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  CircleAvatar(
                                      radius: 17,
                                      child: Text(r.roll,
                                          style:
                                              const TextStyle(fontSize: 11))),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(r.studentName,
                                              style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                  color: _ink)),
                                          Text(
                                              r.parentMarkedDoneAt == null
                                                  ? 'Parent has not marked it done'
                                                  : 'Parent marked done ${_date(r.parentMarkedDoneAt!)}, ${_time(r.parentMarkedDoneAt!)}',
                                              style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: _muted)),
                                        ]),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 4),
                                    decoration: BoxDecoration(
                                        color: _color(r.status)
                                            .withValues(alpha: .12),
                                        borderRadius:
                                            BorderRadius.circular(30)),
                                    child: Text(r.status,
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: _color(r.status))),
                                  ),
                                ]),
                                if (r.evidence.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(spacing: 6, runSpacing: 6, children: [
                                    for (final f in r.evidence)
                                      ActionChip(
                                        avatar: const Icon(Icons.image_outlined,
                                            size: 16),
                                        label: Text(f),
                                        onPressed: () => _toast(context,
                                            'Opening $f (shared by the parent)'),
                                      ),
                                  ]),
                                ],
                                if ((r.feedback ?? '').isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text('Your note: ${r.feedback}',
                                      style: const TextStyle(
                                          fontSize: 13, color: _muted)),
                                ],
                                if (r.status != 'Exempted') ...[
                                  const SizedBox(height: 10),
                                  Row(children: [
                                    if (r.status != 'Verified')
                                      Expanded(
                                        child: FilledButton(
                                            onPressed: r.status == 'Submitted' ||
                                                    r.status ==
                                                        'Needs correction'
                                                ? () => _decide(r, 'Verified')
                                                : null,
                                            child: const Text('Verify')),
                                      ),
                                    if (r.status != 'Verified')
                                      const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                          onPressed: () =>
                                              _decide(r, 'Needs correction'),
                                          child: const Text('Needs correction')),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                        tooltip: 'Exempt',
                                        onPressed: () => _decide(r, 'Exempted'),
                                        icon: const Icon(
                                            Icons.do_not_disturb_on_outlined)),
                                  ]),
                                ],
                              ]),
                        )),
                ],
              ),
            );
          },
        ),
      );
}

class _Count extends StatelessWidget {
  const _Count(this.label, this.value, this.color);
  final String label;
  final int value;
  final Color color;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
              color: color.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$value',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900, color: color)),
            Text(label, style: const TextStyle(fontSize: 12, color: _muted)),
          ]),
        ),
      );
}

/* ================= Parent ↔ school conversations ================= */
/// Teacher / office inbox for parent messages, and a way to start one.
class TeacherParentMessagesPage extends StatelessWidget {
  const TeacherParentMessagesPage(
      {required this.teacherName, required this.students, super.key});
  final String teacherName;

  /// (studentId, studentName, roll) of the teacher's students.
  final List<(String, String, String)> students;

  @override
  Widget build(BuildContext context) {
    return _WorkflowPage<ParentConversation>(
      title: tr('Parent messages'),
      subtitle:
          'Messages parents send from Contact school, and messages you send them. Replies reach the parent app.',
      icon: Icons.forum_rounded,
      emptyTitle: 'No messages yet',
      emptyText: 'When a parent writes to the school, it appears here.',
      load: (repo) => repo.loadParentConversations(),
      floatingAction: (context, reload) => FloatingActionButton.extended(
        onPressed: () async {
          final sent = await _composeToParent(context);
          if (sent) reload();
        },
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Message a parent'),
      ),
      itemBuilder: (context, item, reload) => _ConversationTile(
        item: item,
        asSchool: true,
        onTap: () async {
          await Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ConversationThreadPage(
                  conversationId: item.id, asSchool: true, myName: teacherName)));
          reload();
        },
      ),
    );
  }

  Future<bool> _composeToParent(BuildContext context) async {
    (String, String, String)? student;
    final subject = TextEditingController();
    final message = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Message a parent'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<(String, String, String)>(
                initialValue: student,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Student'),
                items: [
                  for (final s in students)
                    DropdownMenuItem(value: s, child: Text('${s.$2} · Roll ${s.$3}')),
                ],
                onChanged: (v) => setLocal(() => student = v),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: subject,
                  decoration: const InputDecoration(labelText: 'Subject')),
              const SizedBox(height: 10),
              TextField(
                  controller: message,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Message')),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(tr('Cancel'))),
            FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(tr('Send'))),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return false;
    if (student == null ||
        subject.text.trim().isEmpty ||
        message.text.trim().isEmpty) {
      _toast(context, 'Choose a student and write a subject and message.');
      return false;
    }
    await _repo(context).sendSchoolMessageToParent(
        studentId: student!.$1,
        studentName: student!.$2,
        subject: subject.text,
        message: message.text,
        by: teacherName);
    if (context.mounted) _toast(context, 'Sent to ${student!.$2}\'s parent');
    return true;
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile(
      {required this.item, required this.asSchool, required this.onTap});
  final ParentConversation item;
  final bool asSchool;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final last = item.replies.isEmpty ? null : item.replies.last;
    final waitingOnMe = asSchool
        ? (last == null ? !item.startedBySchool : !last.fromSchool)
        : (last == null ? item.startedBySchool : last.fromSchool);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: _Card(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(
              waitingOnMe && item.status != 'Resolved'
                  ? Icons.mark_chat_unread_rounded
                  : Icons.chat_bubble_outline_rounded,
              color: waitingOnMe && item.status != 'Resolved'
                  ? const Color(0xFF3157C8)
                  : _muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.subject,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, color: _ink)),
              const SizedBox(height: 2),
              Text(
                  asSchool
                      ? '${item.parentName ?? 'Parent'} · ${item.studentName ?? ''} · ${item.department}'
                      : (item.startedBySchool
                          ? 'From ${item.startedBy ?? 'school'}'
                          : 'To ${item.department}'),
                  style: const TextStyle(fontSize: 12.5, color: _muted)),
              const SizedBox(height: 5),
              Text(last?.text ?? item.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5, height: 1.35)),
              const SizedBox(height: 5),
              Text(
                  '${item.replies.length + 1} message${item.replies.isEmpty ? '' : 's'} · ${_date(item.lastActivity)}, ${_time(item.lastActivity)}',
                  style: const TextStyle(fontSize: 12, color: _muted)),
            ]),
          ),
          const SizedBox(width: 6),
          _StatusPill(item.status == 'Resolved'
              ? 'Resolved'
              : waitingOnMe
                  ? (asSchool ? 'Reply needed' : 'New reply')
                  : 'Waiting'),
        ]),
      ),
    );
  }
}

/// Shows one conversation and lets either side reply.
class ConversationThreadPage extends StatefulWidget {
  const ConversationThreadPage(
      {required this.conversationId,
      required this.asSchool,
      required this.myName,
      super.key});
  final String conversationId;
  final bool asSchool;
  final String myName;
  @override
  State<ConversationThreadPage> createState() => _ConversationThreadPageState();
}

class _ConversationThreadPageState extends State<ConversationThreadPage> {
  final _text = TextEditingController();
  ParentConversation? _item;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final all = await _repo(context).loadParentConversations();
    if (!mounted) return;
    setState(() =>
        _item = all.where((c) => c.id == widget.conversationId).firstOrNull);
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _item == null) return;
    setState(() => _busy = true);
    try {
      final updated = await _repo(context).replyToParentConversation(_item!.id,
          text: text, fromSchool: widget.asSchool, by: widget.myName);
      if (!mounted) return;
      _text.clear();
      setState(() => _item = updated);
    } catch (_) {
      if (mounted) _toast(context, 'Could not send. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _close() async {
    final updated =
        await _repo(context).closeParentConversation(widget.conversationId);
    if (!mounted) return;
    setState(() => _item = updated);
    _toast(context, 'Conversation closed');
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    return Scaffold(
      appBar: AppBar(
        title: Text(item?.subject ?? tr('Conversation')),
        actions: [
          if (widget.asSchool && item != null && item.status != 'Resolved')
            TextButton(onPressed: _close, child: const Text('Close')),
        ],
      ),
      body: item == null
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Expanded(
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Text(
                      widget.asSchool
                          ? '${item.parentName ?? 'Parent'} · ${item.studentName ?? ''} · ${item.department}'
                          : (item.startedBySchool
                              ? 'From ${item.startedBy ?? 'school'}'
                              : 'To ${item.department}'),
                      style: const TextStyle(color: _muted, fontSize: 13)),
                  const SizedBox(height: 12),
                  _Bubble(
                      who: item.startedBySchool
                          ? (item.startedBy ?? 'School')
                          : (item.parentName ?? 'Parent'),
                      text: item.message,
                      at: item.createdAt,
                      mine: item.startedBySchool == widget.asSchool),
                  for (final r in item.replies)
                    _Bubble(
                        who: r.by,
                        text: r.text,
                        at: r.at,
                        mine: r.fromSchool == widget.asSchool),
                  if (item.status == 'Resolved')
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Center(
                          child: Text('This conversation is closed.',
                              style: TextStyle(color: _muted))),
                    ),
                ]),
              ),
              if (item.status != 'Resolved')
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                    child: Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _text,
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                              hintText: widget.asSchool
                                  ? 'Reply to the parent'
                                  : 'Reply to the school'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                          onPressed: _busy ? null : _send,
                          icon: const Icon(Icons.send_rounded)),
                    ]),
                  ),
                ),
            ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(
      {required this.who,
      required this.text,
      required this.at,
      required this.mine});
  final String who;
  final String text;
  final DateTime at;
  final bool mine;
  @override
  Widget build(BuildContext context) => Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: mine ? const Color(0xFFE8EEFF) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(text, style: const TextStyle(fontSize: 14, height: 1.4)),
            const SizedBox(height: 5),
            Text('$who · ${_date(at)}, ${_time(at)}',
                style: const TextStyle(fontSize: 11.5, color: _muted)),
          ]),
        ),
      );
}

/// Parent side: every conversation with the school, newest first.
class ParentConversationList extends StatefulWidget {
  const ParentConversationList(
      {required this.parentName, this.refreshKey = 0, super.key});
  final String parentName;
  final int refreshKey;
  @override
  State<ParentConversationList> createState() => _ParentConversationListState();
}

class _ParentConversationListState extends State<ParentConversationList> {
  late Future<List<ParentConversation>> _future;
  @override
  void initState() {
    super.initState();
    _future = _repo(context).loadParentConversations();
  }

  @override
  void didUpdateWidget(covariant ParentConversationList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey) {
      _future = _repo(context).loadParentConversations();
    }
  }

  void _reload() =>
      setState(() => _future = _repo(context).loadParentConversations());

  @override
  Widget build(BuildContext context) => FutureBuilder<List<ParentConversation>>(
        future: _future,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <ParentConversation>[];
          if (items.isEmpty) return const SizedBox.shrink();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 18),
            const Text('Conversations',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w900, color: _ink)),
            const SizedBox(height: 8),
            for (final c in items)
              _ConversationTile(
                item: c,
                asSchool: false,
                onTap: () async {
                  await Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => ConversationThreadPage(
                          conversationId: c.id,
                          asSchool: false,
                          myName: widget.parentName)));
                  _reload();
                },
              ),
          ]);
        },
      );
}

/* ==================== Parent: offline payment proof ==================== */
class ParentPaymentProofSection extends StatefulWidget {
  const ParentPaymentProofSection(
      {required this.studentId,
      required this.studentName,
      required this.feeTitles,
      super.key});
  final String studentId;
  final String studentName;
  final List<String> feeTitles;
  @override
  State<ParentPaymentProofSection> createState() =>
      _ParentPaymentProofSectionState();
}

class _ParentPaymentProofSectionState extends State<ParentPaymentProofSection> {
  late Future<List<PaymentProof>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo(context).loadPaymentProofs();
  }

  void _reload() => setState(() => _future = _repo(context).loadPaymentProofs());

  Future<void> _open() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PaymentProofForm(
          studentId: widget.studentId,
          studentName: widget.studentName,
          feeTitles: widget.feeTitles,
          repo: _repo(context)),
    );
    if (sent == true && mounted) {
      _toast(context, 'Proof sent. The accounts office will check it and update your fee.');
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<PaymentProof>>(
        future: _future,
        builder: (context, snapshot) {
          final proofs = (snapshot.data ?? const <PaymentProof>[])
              .where((p) => p.studentId == widget.studentId)
              .toList();
          return Container(
            margin: const EdgeInsets.only(top: 14, bottom: 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _line),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.receipt_long_rounded, color: Color(0xFF3157C8)),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Paid outside the app?',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w900, color: _ink)),
                ),
              ]),
              const SizedBox(height: 4),
              const Text(
                  'Bank transfer, UPI to the school account or cheque: send the receipt so the accounts office can update your fee.',
                  style: TextStyle(fontSize: 13, color: _muted, height: 1.35)),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _open,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: const Text('Upload payment proof'),
                ),
              ),
              for (final p in proofs) ...[
                const Divider(height: 22),
                Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('₹${p.amount.toStringAsFixed(0)} · ${p.mode}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, color: _ink)),
                          Text(
                              '${p.feeTitle} · Ref ${p.reference} · paid ${_date(p.paidOn)}',
                              style: const TextStyle(
                                  fontSize: 12.5, color: _muted)),
                          if ((p.note ?? '').isNotEmpty)
                            Text(p.note!,
                                style: const TextStyle(
                                    fontSize: 12.5, color: _muted)),
                        ]),
                  ),
                  _StatusPill(p.status == 'Approved' ? 'Approved' : p.status),
                ]),
              ],
            ]),
          );
        },
      );
}

class _PaymentProofForm extends StatefulWidget {
  const _PaymentProofForm(
      {required this.studentId,
      required this.studentName,
      required this.feeTitles,
      required this.repo});
  final String studentId;
  final String studentName;
  final List<String> feeTitles;
  final OrisonRepository repo;
  @override
  State<_PaymentProofForm> createState() => _PaymentProofFormState();
}

class _PaymentProofFormState extends State<_PaymentProofForm> {
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  late String _fee =
      widget.feeTitles.isEmpty ? 'School fee' : widget.feeTitles.first;
  String _mode = 'Bank transfer';
  DateTime _paidOn = DateTime.now();
  String? _file;
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png']);
    if (result != null && result.files.isNotEmpty && mounted) {
      setState(() => _file = result.files.single.name);
    }
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repo.submitPaymentProof(
        studentId: widget.studentId,
        studentName: widget.studentName,
        feeTitle: _fee,
        amount: double.tryParse(_amount.text.replaceAll(',', '').trim()) ?? 0,
        mode: _mode,
        reference: _reference.text,
        paidOn: _paidOn,
        fileName: _file ?? '',
      );
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError catch (e) {
      setState(() => _error = '${e.message}');
    } catch (_) {
      setState(() => _error = 'Could not send. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            18, 0, 18, MediaQuery.of(context).viewInsets.bottom + 18),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Upload payment proof',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(widget.studentName, style: const TextStyle(color: _muted)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _fee,
              decoration: const InputDecoration(labelText: 'Fee'),
              items: [
                for (final f in {...widget.feeTitles, 'School fee'})
                  DropdownMenuItem(value: f, child: Text(f)),
              ],
              onChanged: (v) => setState(() => _fee = v ?? _fee),
            ),
            const SizedBox(height: 10),
            TextField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Amount paid (₹)')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _mode,
              decoration: const InputDecoration(labelText: 'How you paid'),
              items: const [
                DropdownMenuItem(value: 'Bank transfer', child: Text('Bank transfer (NEFT / IMPS)')),
                DropdownMenuItem(value: 'UPI', child: Text('UPI to school account')),
                DropdownMenuItem(value: 'Cheque', child: Text('Cheque')),
                DropdownMenuItem(value: 'Cash deposit', child: Text('Cash deposit at bank')),
              ],
              onChanged: (v) => setState(() => _mode = v ?? _mode),
            ),
            const SizedBox(height: 10),
            TextField(
                controller: _reference,
                decoration: InputDecoration(
                    labelText: _mode == 'Cheque'
                        ? 'Cheque number'
                        : 'Transaction / UTR reference')),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text('Paid on ${_date(_paidOn)}'),
              trailing: const Text('Change'),
              onTap: () async {
                final picked = await showDatePicker(
                    context: context,
                    initialDate: _paidOn,
                    firstDate: DateTime.now().subtract(const Duration(days: 120)),
                    lastDate: DateTime.now());
                if (picked != null) setState(() => _paidOn = picked);
              },
            ),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.attach_file_rounded),
              label: Text(_file ?? 'Attach receipt or screenshot'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: _red)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_busy ? 'Sending…' : 'Send to accounts office')),
            ),
          ]),
        ),
      );
}


/* ===================== Staff self-service (Teacher app) ===================== */

final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

class _Section extends StatelessWidget {
  const _Section(this.title, [this.subtitle = '']);
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _ink)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 13, color: _muted, height: 1.35)),
          ],
        ]),
      );
}

Widget _kv(String k, String v, {bool bold = false, Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(child: Text(k, style: TextStyle(fontSize: 14, color: bold ? _ink : _muted, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
        Text(v, style: TextStyle(fontSize: 14, color: color ?? _ink, fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
      ]),
    );

/// My pay: monthly payslips (from HR & Payroll) and salary advances.
class TeacherMyPayPage extends StatefulWidget {
  const TeacherMyPayPage({super.key, required this.teacherName});
  final String teacherName;
  @override
  State<TeacherMyPayPage> createState() => _TeacherMyPayPageState();
}

class _TeacherMyPayPageState extends State<TeacherMyPayPage> {
  late Future<(List<Payslip>, List<SalaryAdvance>)> future;

  @override
  void initState() {
    super.initState();
    future = _load();
  }

  Future<(List<Payslip>, List<SalaryAdvance>)> _load() async {
    final repo = _repo(context);
    final slips = await repo.loadMyPayslips(widget.teacherName);
    final advances = await repo.loadMyAdvances(widget.teacherName);
    return (slips, advances);
  }

  void _reload() => setState(() => future = _load());

  Future<void> _requestAdvance() async {
    final draft = await showModalBottomSheet<(double, int, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AdvanceForm(),
    );
    if (draft == null || !mounted) return;
    await _repo(context).requestSalaryAdvance(
        staffName: widget.teacherName, amount: draft.$1, months: draft.$2, reason: draft.$3);
    if (!mounted) return;
    _toast(context, 'Advance request sent to the Principal for approval');
    _reload();
  }

  void _openSlip(Payslip p) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Payslip · ${DateFormat('MMMM yyyy').format(p.month)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _ink)),
              const SizedBox(height: 4),
              Text('${widget.teacherName} · Paid days ${p.paidDays % 1 == 0 ? p.paidDays.toStringAsFixed(0) : p.paidDays} of ${p.workingDays}',
                  style: const TextStyle(fontSize: 13, color: _muted)),
              const SizedBox(height: 14),
              const Text('Earnings', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _ink)),
              for (final l in p.earnings) _kv(l.label, _inr.format(l.amount)),
              _kv('Gross pay', _inr.format(p.gross), bold: true),
              const Divider(height: 24),
              const Text('Deductions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _ink)),
              for (final l in p.deductions) _kv(l.label, '− ${_inr.format(l.amount)}', color: _red),
              _kv('Total deductions', '− ${_inr.format(p.totalDeductions)}', bold: true, color: _red),
              const Divider(height: 24),
              _kv('Net pay', _inr.format(p.net), bold: true, color: _green),
              if (p.paidOn != null) _kv('Paid on', '${_date(p.paidOn!)} · ${p.bankRef}'),
              const SizedBox(height: 12),
              const Text('This payslip comes from HR & Payroll. For a printed copy, ask the accounts office.',
                  style: TextStyle(fontSize: 12.5, color: _muted, height: 1.4)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('My pay'))),
        body: RefreshIndicator(
          onRefresh: () async => _reload(),
          child: FutureBuilder<(List<Payslip>, List<SalaryAdvance>)>(
            future: future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError || snap.data == null) {
                return _Empty(icon: Icons.cloud_off_rounded, title: tr('Could not load'), text: 'Pull down to try again.');
              }
              final (slips, advances) = snap.data!;
              final active = advances.where((a) => a.status == 'Active').toList();
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                children: [
                  const _Intro(
                      title: 'My pay',
                      subtitle: 'Monthly payslips and salary advances, from the school\'s HR & Payroll.',
                      icon: Icons.account_balance_wallet_rounded),
                  const _Section('Payslips', 'Tap a month to see the full breakdown.'),
                  if (slips.isEmpty)
                    const _Empty(icon: Icons.receipt_long_rounded, title: 'No payslips yet')
                  else
                    for (final p in slips)
                      InkWell(
                        onTap: () => _openSlip(p),
                        borderRadius: BorderRadius.circular(18),
                        child: _Card(
                          child: Row(children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(DateFormat('MMMM yyyy').format(p.month),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _ink)),
                                const SizedBox(height: 3),
                                Text('Gross ${_inr.format(p.gross)} · Deductions ${_inr.format(p.totalDeductions)}',
                                    style: const TextStyle(fontSize: 13, color: _muted)),
                              ]),
                            ),
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(_inr.format(p.net),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _ink)),
                              const SizedBox(height: 4),
                              _StatusPill(p.status),
                            ]),
                          ]),
                        ),
                      ),
                  _Section('Salary advances',
                      active.isEmpty ? 'No advance is being recovered now.' : 'Recovered from your salary every month.'),
                  for (final a in advances)
                    _Card(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(
                              child: Text(_inr.format(a.amount),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: _ink))),
                          _StatusPill(a.status),
                        ]),
                        const SizedBox(height: 4),
                        Text(a.reason, style: const TextStyle(fontSize: 14, color: _ink, height: 1.35)),
                        const SizedBox(height: 8),
                        if (a.status == 'Active') ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                                value: a.amount == 0 ? 0 : a.recovered / a.amount,
                                minHeight: 8,
                                backgroundColor: const Color(0xFFEFF2F7),
                                color: _green),
                          ),
                          const SizedBox(height: 8),
                          _kv('Recovered so far', _inr.format(a.recovered)),
                          _kv('Balance', _inr.format(a.balance), bold: true),
                          _kv('Monthly deduction', _inr.format(a.monthly)),
                        ] else ...[
                          _kv('Repay over', '${a.months} months · ${_inr.format(a.monthly)} a month'),
                          _kv('Requested', _date(a.requestedOn)),
                          if (a.note.isNotEmpty)
                            Text(a.note, style: const TextStyle(fontSize: 13, color: _muted, height: 1.35)),
                        ],
                      ]),
                    ),
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    onPressed: _requestAdvance,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Request a salary advance'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _AdvanceForm extends StatefulWidget {
  const _AdvanceForm();
  @override
  State<_AdvanceForm> createState() => _AdvanceFormState();
}

class _AdvanceFormState extends State<_AdvanceForm> {
  final amount = TextEditingController();
  final reason = TextEditingController();
  int months = 6;

  @override
  void dispose() {
    amount.dispose();
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = double.tryParse(amount.text.replaceAll(',', '')) ?? 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          const Text('Request a salary advance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _ink)),
          const SizedBox(height: 4),
          const Text('The Principal approves it, then it is recovered from your salary.', style: TextStyle(fontSize: 13, color: _muted)),
          const SizedBox(height: 16),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Amount (₹)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: months,
            decoration: const InputDecoration(labelText: 'Repay over', border: OutlineInputBorder()),
            items: [for (final m in [1, 2, 3, 4, 6, 8, 10, 12]) DropdownMenuItem(value: m, child: Text('$m month${m == 1 ? '' : 's'}'))],
            onChanged: (v) => setState(() => months = v ?? months),
          ),
          if (value > 0) ...[
            const SizedBox(height: 6),
            Text('About ${_inr.format((value / months).ceil())} will be deducted each month.',
                style: const TextStyle(fontSize: 13, color: _muted)),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: reason,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Reason', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () {
              if (value < 500) return _toast(context, 'Enter an amount of at least ₹500');
              if (reason.text.trim().length < 5) return _toast(context, 'Write a short reason');
              Navigator.pop(context, (value, months, reason.text.trim()));
            },
            child: const Text('Send for approval'),
          ),
        ]),
      ),
    );
  }
}

/// My attendance: the teacher's own biometric punches, with late marks and a way to ask for a correction.
class TeacherMyAttendancePage extends StatefulWidget {
  const TeacherMyAttendancePage({super.key, required this.teacherName});
  final String teacherName;
  @override
  State<TeacherMyAttendancePage> createState() => _TeacherMyAttendancePageState();
}

class _TeacherMyAttendancePageState extends State<TeacherMyAttendancePage> {
  late Future<List<PunchDay>> future = _repo(context).loadMyPunches(widget.teacherName);
  final asked = <DateTime>{};

  Future<void> _askCorrection(PunchDay d) async {
    final why = await _askText(context,
        title: 'Ask for a correction', label: 'What happened? (for example, the device did not read my finger)');
    if (why == null || why.trim().isEmpty || !mounted) return;
    await _repo(context).raiseStaffRequest(
        staffName: widget.teacherName,
        type: 'Attendance correction',
        title: 'Correct late mark on ${_date(d.date)} (in at ${_time(d.inTime!)})',
        details: why.trim());
    if (!mounted) return;
    setState(() => asked.add(d.date));
    _toast(context, 'Correction request sent to the Principal');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('My attendance'))),
        body: FutureBuilder<List<PunchDay>>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            final days = snap.data ?? const <PunchDay>[];
            final late = days.where((d) => d.status == 'Late').toList();
            final onTime = days.where((d) => d.status == 'On time' || d.status == 'In school').length;
            final leave = days.where((d) => d.status == 'On leave').length;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                const _Intro(
                    title: 'My attendance',
                    subtitle: 'From the school\'s biometric device. Shift starts 8:30 AM, with 10 minutes\' grace.',
                    icon: Icons.fingerprint_rounded),
                const SizedBox(height: 14),
                Row(children: [
                  _Count('On time', onTime, _green),
                  const SizedBox(width: 10),
                  _Count('Late', late.length, _red),
                  const SizedBox(width: 10),
                  _Count('On leave', leave, _amber),
                ]),
                if (late.isNotEmpty) ...[
                  const _Section('Late alerts', 'If a late mark is wrong, ask the Principal to correct it.'),
                  for (final d in late)
                    _Card(
                      child: Row(children: [
                        const Icon(Icons.schedule_rounded, color: _red),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Late on ${_date(d.date)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: _ink)),
                            Text('In at ${_time(d.inTime!)} · ${d.lateMinutes} min after 8:30 AM',
                                style: const TextStyle(fontSize: 13, color: _muted)),
                          ]),
                        ),
                        asked.contains(d.date)
                            ? const _StatusPill('Pending')
                            : TextButton(onPressed: () => _askCorrection(d), child: const Text('Correct')),
                      ]),
                    ),
                ],
                const _Section('Last two weeks'),
                for (final d in days)
                  _Card(
                    child: Row(children: [
                      SizedBox(
                        width: 104,
                        child: Text(_date(d.date),
                            maxLines: 1, softWrap: false, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: _ink)),
                      ),
                      Expanded(
                        child: Text(
                          d.inTime == null
                              ? (d.status == 'Holiday' ? 'Sunday' : 'No punch')
                              : '${_time(d.inTime!)} → ${d.outTime == null ? 'not out yet' : _time(d.outTime!)}',
                          style: const TextStyle(fontSize: 13.5, color: _muted),
                        ),
                      ),
                      _StatusPill(d.status),
                    ]),
                  ),
              ],
            );
          },
        ),
      );
}

/// Requests a teacher raises for the Director (same as website Approvals → Raise a request).
class TeacherRequestsPage extends StatefulWidget {
  const TeacherRequestsPage({super.key, required this.teacherName});
  final String teacherName;
  @override
  State<TeacherRequestsPage> createState() => _TeacherRequestsPageState();
}

class _TeacherRequestsPageState extends State<TeacherRequestsPage> {
  /// Bumped after each new request so the list loads again with it at the top.
  int version = 0;

  Future<void> _raise() async {
    final draft = await showModalBottomSheet<(String, String, String, double?)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _RequestForm(),
    );
    if (draft == null || !mounted) return;
    await _repo(context).raiseStaffRequest(
        staffName: widget.teacherName, type: draft.$1, title: draft.$2, details: draft.$3, amount: draft.$4);
    if (!mounted) return;
    setState(() => version++);
    _toast(context, 'Request sent to the Principal');
  }

  @override
  Widget build(BuildContext context) => _WorkflowPage<StaffRequest>(
        key: ValueKey(version),
        title: tr('My requests'),
        subtitle: 'Ask the Principal for supplies, an event, a correction or anything else. You see the decision here.',
        icon: Icons.outbox_rounded,
        load: (repo) => repo.loadMyRequests(widget.teacherName),
        emptyTitle: 'No requests yet',
        emptyText: 'Tap "Raise a request" to send one.',
        floatingAction: (context, reload) => FloatingActionButton.extended(
          onPressed: _raise,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Raise a request'),
        ),
        itemBuilder: (context, r, reload) => _Card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(r.type, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: _muted))),
              _StatusPill(r.status),
            ]),
            const SizedBox(height: 6),
            Text(r.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _ink)),
            const SizedBox(height: 4),
            Text(r.details, style: const TextStyle(fontSize: 14, color: _ink, height: 1.35)),
            const SizedBox(height: 8),
            Text('${_date(r.raisedOn)}${r.amount != null ? ' · ${_inr.format(r.amount)}' : ''}',
                style: const TextStyle(fontSize: 12.5, color: _muted)),
            if (r.decisionNote.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFF6F7FA), borderRadius: BorderRadius.circular(12)),
                child: Text('Principal: ${r.decisionNote}', style: const TextStyle(fontSize: 13.5, color: _ink, height: 1.35)),
              ),
            ],
          ]),
        ),
      );
}

const _requestTypes = ['Purchase / supplies', 'Event / activity', 'Training / course', 'Attendance correction', 'Other'];

class _RequestForm extends StatefulWidget {
  const _RequestForm();
  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> {
  String type = _requestTypes.first;
  final title = TextEditingController();
  final details = TextEditingController();
  final amount = TextEditingController();

  @override
  void dispose() {
    title.dispose();
    details.dispose();
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            const Text('Raise a request', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _ink)),
            const SizedBox(height: 4),
            const Text('It goes to the Principal\'s Approvals. Staff leave has its own page.', style: TextStyle(fontSize: 13, color: _muted)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
              items: [for (final t in _requestTypes) DropdownMenuItem(value: t, child: Text(t))],
              onChanged: (v) => setState(() => type = v ?? type),
            ),
            const SizedBox(height: 12),
            TextField(controller: title, decoration: const InputDecoration(labelText: 'What do you need?', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
                controller: details,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Details and reason', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cost in ₹ (optional)', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () {
                if (title.text.trim().length < 4) return _toast(context, 'Write what you need');
                if (details.text.trim().length < 5) return _toast(context, 'Add a short reason');
                final cost = double.tryParse(amount.text.replaceAll(',', '').trim());
                Navigator.pop(context, (type, title.text.trim(), details.text.trim(), cost));
              },
              child: const Text('Send to the Principal'),
            ),
          ]),
        ),
      );
}

/* =============== Parent: arrived / left school (biometric device) =============== */

class ParentArrivalAlertsPage extends StatelessWidget {
  const ParentArrivalAlertsPage({super.key});

  @override
  Widget build(BuildContext context) => _WorkflowPage<GateEvent>(
        title: tr('Arrival alerts'),
        subtitle: 'You get a notification when your child enters or leaves school through the biometric gate.',
        icon: Icons.sensor_door_rounded,
        load: (repo) => repo.loadGateEvents(),
        emptyTitle: 'No gate records yet',
        itemBuilder: (context, e, reload) => _Card(
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: (e.kind == 'Late' ? _red : _green).withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
              child: Icon(e.kind == 'Left' ? Icons.logout_rounded : Icons.login_rounded,
                  color: e.kind == 'Late' ? _red : _green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                    e.kind == 'Left'
                        ? '${e.studentName.split(' ').first} left school'
                        : e.kind == 'Late'
                            ? '${e.studentName.split(' ').first} arrived late'
                            : '${e.studentName.split(' ').first} arrived at school',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: _ink)),
                Text('${_dayLabel(e.time)} · ${_time(e.time)} · ${e.device}', style: const TextStyle(fontSize: 13, color: _muted)),
              ]),
            ),
            _StatusPill(e.kind == 'Late' ? 'Late' : e.kind),
          ]),
        ),
      );
}
