import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../data/orison_repository.dart';
import '../l10n/strings.dart';
import '../models/saved_record.dart';

const _muted = Color(0xFF68758A);

/// Said wherever staff notes are kept, so nobody thinks another person has received them.
const kSavedOnPhone =
    'Saved on this phone only. Nobody else is told until the school server is connected.';

void showNote(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// Saves a record and says plainly whether it worked.
Future<SavedRecord?> saveRecordWithNote(BuildContext context,
    {required String area,
    required String title,
    required String details,
    String status = 'Saved'}) async {
  try {
    final record = await context.read<OrisonRepository>().saveRecord(
        area: area, title: title, details: details, status: status);
    if (context.mounted) showNote(context, 'Saved on this phone.');
    return record;
  } catch (_) {
    if (context.mounted) {
      showNote(context, 'Could not save. Please try again.');
    }
    return null;
  }
}

/// A small form: an optional choice and one note. Returns what was saved, or null.
Future<SavedRecord?> askAndSaveRecord(
  BuildContext context, {
  required String area,
  required String title,
  required String noteLabel,
  String? choiceLabel,
  List<String> choices = const [],
  String button = 'Save',
  String status = 'Saved',
}) async {
  final answer = await showModalBottomSheet<(String?, String)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RecordForm(
        title: title,
        noteLabel: noteLabel,
        choiceLabel: choiceLabel,
        choices: choices,
        button: button),
  );
  if (answer == null || !context.mounted) return null;
  return saveRecordWithNote(context,
      area: area,
      title: answer.$1 == null ? title : '$title · ${answer.$1}',
      details: answer.$2,
      status: status);
}

class _RecordForm extends StatefulWidget {
  const _RecordForm(
      {required this.title,
      required this.noteLabel,
      required this.choiceLabel,
      required this.choices,
      required this.button});
  final String title;
  final String noteLabel;
  final String? choiceLabel;
  final List<String> choices;
  final String button;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  final note = TextEditingController();
  String? choice;
  String? error;

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  void _save() {
    if (widget.choices.isNotEmpty && choice == null) {
      setState(() => error = '${widget.choiceLabel}: please choose one.');
    } else if (note.text.trim().length < 3) {
      setState(() => error = 'Please write a short note.');
    } else {
      Navigator.pop(context, (choice, note.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            18, 18, 18, 18 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            if (widget.choices.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                isExpanded: true,
                decoration: InputDecoration(labelText: widget.choiceLabel),
                items: [
                  for (final c in widget.choices)
                    DropdownMenuItem(value: c, child: Text(c))
                ],
                onChanged: (v) => setState(() => choice = v),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: note,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                  labelText: widget.noteLabel, alignLabelWithHint: true),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error!,
                    style: const TextStyle(
                        color: Color(0xFFB42318), fontSize: 13)),
              ),
            const SizedBox(height: 10),
            const Text(kSavedOnPhone,
                style: TextStyle(fontSize: 12, color: _muted)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(tr('Cancel')))),
              const SizedBox(width: 10),
              Expanded(
                  child: FilledButton(
                      onPressed: _save, child: Text(widget.button))),
            ]),
          ],
        ),
      );
}

/// The records already saved for a screen, newest first.
class SavedRecordsList extends StatelessWidget {
  const SavedRecordsList(
      {required this.records, this.heading = 'Saved', super.key});
  final List<SavedRecord> records;
  final String heading;

  @override
  Widget build(BuildContext context) => records.isEmpty
      ? const SizedBox.shrink()
      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 14),
          Text('$heading (${records.length})',
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          const Text(kSavedOnPhone,
              style: TextStyle(fontSize: 12, color: _muted)),
          const SizedBox(height: 8),
          for (final r in records)
            Card(
              child: ListTile(
                title: Text(r.title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                    '${r.details}${r.details.isEmpty ? '' : '\n'}${DateFormat('d MMM, h:mm a').format(r.savedAt)}',
                    style: const TextStyle(fontSize: 12.5, height: 1.4)),
                trailing: Text(r.status,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ),
        ]);
}

/// Loads the records of one area and reloads after a save.
mixin SavedRecordsState<T extends StatefulWidget> on State<T> {
  String get recordsArea;
  List<SavedRecord> records = const [];

  @override
  void initState() {
    super.initState();
    reloadRecords();
  }

  Future<void> reloadRecords() async {
    final area = recordsArea;
    final List<SavedRecord> rows;
    try {
      rows = await context.read<OrisonRepository>().loadSavedRecords(area);
    } catch (_) {
      return;
    }
    if (mounted) setState(() => records = rows);
  }
}

/// The built-in PDF font has no bullets, long dashes or rupee sign; write them in plain letters.
String pdfText(String text) => text
    .replaceAll('₹', 'Rs. ')
    .replaceAll(RegExp('[·•]'), '-')
    .replaceAll(RegExp('[–—]'), '-')
    .replaceAll(RegExp('[‘’]'), "'")
    .replaceAll(RegExp('[“”]'), '"');

/// Goes up after every save made with [NoteButton], so the lists below reload.
final _recordsVersion = ValueNotifier<int>(0);

/// A button that really keeps a note, with who or what it is about.
class NoteButton extends StatelessWidget {
  const NoteButton({
    required this.area,
    required this.about,
    this.label = 'Add a note',
    this.noteLabel = 'What did you decide or do?',
    this.choiceLabel,
    this.choices = const [],
    this.status = 'Note',
    this.filled = false,
    super.key,
  });
  final String area;
  final String about;
  final String label;
  final String noteLabel;
  final String? choiceLabel;
  final List<String> choices;
  final String status;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    Future<void> write() async {
      final done = await askAndSaveRecord(context,
          area: area,
          title: about,
          noteLabel: noteLabel,
          choiceLabel: choiceLabel,
          choices: choices,
          status: status);
      if (done != null) _recordsVersion.value++;
    }

    return filled
        ? FilledButton.icon(
            onPressed: write,
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: Text(label))
        : OutlinedButton.icon(
            onPressed: write,
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: Text(label));
  }
}

/// The saved notes of one area. Reloads by itself after a save.
class SavedRecordsSection extends StatefulWidget {
  const SavedRecordsSection(
      {required this.area, this.heading = 'Your notes', this.onLoaded, super.key});
  final String area;
  final String heading;
  final ValueChanged<List<SavedRecord>>? onLoaded;

  @override
  State<SavedRecordsSection> createState() => _SavedRecordsSectionState();
}

class _SavedRecordsSectionState extends State<SavedRecordsSection>
    with SavedRecordsState {
  @override
  String get recordsArea => widget.area;

  @override
  void initState() {
    super.initState();
    _recordsVersion.addListener(reloadRecords);
  }

  @override
  void dispose() {
    _recordsVersion.removeListener(reloadRecords);
    super.dispose();
  }

  @override
  Future<void> reloadRecords() async {
    await super.reloadRecords();
    if (mounted) widget.onLoaded?.call(records);
  }

  @override
  Widget build(BuildContext context) =>
      SavedRecordsList(records: records, heading: widget.heading);
}
