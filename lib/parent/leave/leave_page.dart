import 'package:orison_parent_app/parent/leave/widgets/leave_shimmer.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/parent/parent_all_pages.dart';
import 'package:orison_parent_app/shared/widgets/parent_module_page.dart';

const orisonRed = AppColors.primary;
const ink = AppColors.ink;
const canvas = AppColors.canvas;
const _muted = AppColors.muted;

final money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final shortDate = DateFormat('dd MMM yyyy');

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});
  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  static const _leaveTypes = [
    'Medical leave',
    'Sick leave',
    'Family event',
    'Personal leave',
    'Emergency leave',
    'Other',
  ];

  DateTimeRange? _range;
  String _leaveType = _leaveTypes.first;
  String? _attachmentName;
  final _description = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final value = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: _range,
      helpText: 'Select leave dates',
      saveText: 'Use these dates',
    );
    if (value != null && mounted) {
      setState(() => _range = value);
    }
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty && mounted) {
      setState(() => _attachmentName = result.files.single.name);
    }
  }

  void _submit(ParentReady ready) {
    final range = _range;
    if (range == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Select the leave dates from the calendar.')),
      );
      return;
    }
    context.read<ParentBloc>().add(LeaveSubmitted(
          studentId: ready.student.id,
          from: range.start,
          to: range.end,
          type: _leaveType,
          description: _description.text.trim(),
          attachmentName: _attachmentName,
        ));
    setState(() {
      _range = null;
      _leaveType = _leaveTypes.first;
      _attachmentName = null;
      _description.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Leave requests')),
        body: const LeaveShimmer(),
      );
    }
    final ready = parentState;
    final requests = ready.data.leaveRequests;
    final pending = requests.where((item) => item.status == 'Pending').length;
    final approved = requests.where((item) => item.status == 'Approved').length;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F9),
      appBar: AppBar(title: Text('Student leave')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _LeaveHero(),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5E5EA)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .035),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: Color(0xFFEAF4FF),
                  child: Icon(Icons.add_task_rounded,
                      color: Color(0xFF3157C8), size: 21),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Apply new leave',
                            style: TextStyleHelper.instance.title17BlackPlusJakartaSans),
                        Text('The class teacher will review this request',
                            style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                      ]),
                ),
              ]),
              const SizedBox(height: 18),
              const _LeaveFieldLabel(
                  number: '1', label: 'Select dates from calendar'),
              const SizedBox(height: 9),
              _LeaveDateSelector(range: _range, onTap: _pickRange),
              const SizedBox(height: 18),
              const _LeaveFieldLabel(number: '2', label: 'Choose leave type'),
              const SizedBox(height: 9),
              DropdownButtonFormField<String>(
                value: _leaveType,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.category_outlined),
                  labelText: 'Type of leave',
                ),
                items: _leaveTypes
                    .map((type) =>
                        DropdownMenuItem(value: type, child: Text(type)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _leaveType = value);
                },
              ),
              const SizedBox(height: 18),
              const _LeaveFieldLabel(
                  number: '3', label: 'Description and attachment'),
              const SizedBox(height: 9),
              TextField(
                controller: _description,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Add any details the class teacher should know',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 66),
                    child: Icon(Icons.notes_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 11),
              LeaveAttachmentField(
                fileName: _attachmentName,
                onAttach: _pickAttachment,
                onRemove: () => setState(() => _attachmentName = null),
              ),
              const SizedBox(height: 17),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: () => _submit(ready),
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3157C8)),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: Text('Submit leave request'),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          Text('Leave request summary',
              style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
          const SizedBox(height: 4),
          Text('Current academic year',
              style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          const SizedBox(height: 11),
          Row(children: [
            Expanded(
              child: _LeaveSummaryCard(
                label: 'Applied',
                value: '${requests.length}',
                icon: Icons.description_outlined,
                color: const Color(0xFF3157C8),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _LeaveSummaryCard(
                label: 'Pending',
                value: '$pending',
                icon: Icons.hourglass_top_rounded,
                color: const Color(0xFFD57912),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _LeaveSummaryCard(
                label: 'Approved',
                value: '$approved',
                icon: Icons.verified_rounded,
                color: const Color(0xFF07966C),
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(
              child: Text('Request history',
                  style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
            ),
            Text('${requests.length} requests',
                style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          ]),
          const SizedBox(height: 11),
          ...requests.map((request) => _LeaveRequestCard(request: request)),
        ],
      ),
    );
  }
}

class _LeaveHero extends StatelessWidget {
  const _LeaveHero();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF253657), Color(0xFF3D6692), Color(0xFF28A18B)],
          ),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3D6692).withValues(alpha: .22),
              blurRadius: 23,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: Colors.white12,
            child: Icon(Icons.medical_information_rounded,
                color: Colors.white, size: 28),
          ),
          SizedBox(width: 13),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('LEAVE REQUEST CENTER',
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1)),
              SizedBox(height: 4),
              Text('Marcus Thorne',
                  style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: Colors.white)),
              Text('Grade 11 · Section B · Roll 042',
                  style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white70)),
            ]),
          ),
        ]),
      );
}

class _LeaveFieldLabel extends StatelessWidget {
  const _LeaveFieldLabel({required this.number, required this.label});
  final String number;
  final String label;

  @override
  Widget build(BuildContext context) => Row(children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: const Color(0xFF253657),
          child: Text(number,
              style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Colors.white)),
        ),
        const SizedBox(width: 7),
        Text(label,
            style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans),
      ]);
}

class _LeaveDateSelector extends StatelessWidget {
  const _LeaveDateSelector({required this.range, required this.onTap});
  final DateTimeRange? range;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days =
        range == null ? 0 : range!.end.difference(range!.start).inDays + 1;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              range == null ? const Color(0xFFF8F9FB) : const Color(0xFFEAF4FF),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
              color: range == null
                  ? const Color(0xFFDCDDE3)
                  : const Color(0xFFA9C7EC)),
        ),
        child: range == null
            ? Row(children: [
                Icon(Icons.date_range_rounded, color: Color(0xFF3157C8)),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Tap to select start and end dates',
                      style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                ),
                Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
              ])
            : Row(children: [
                _LeaveDateValue(label: 'FROM', date: range!.start),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.arrow_forward_rounded,
                      color: Color(0xFF7E9ABA), size: 18),
                ),
                _LeaveDateValue(label: 'TO', date: range!.end),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3157C8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('$days ${days == 1 ? 'day' : 'days'}',
                      style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Colors.white)),
                ),
              ]),
      ),
    );
  }
}

class _LeaveDateValue extends StatelessWidget {
  const _LeaveDateValue({required this.label, required this.date});
  final String label;
  final DateTime date;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Color(0xFF7E9ABA))),
          const SizedBox(height: 3),
          Text(DateFormat('dd MMM').format(date),
              style: TextStyleHelper.instance.body12BlackPlusJakartaSans.copyWith(color: Color(0xFF253657))),
        ],
      );
}

class LeaveAttachmentField extends StatelessWidget {
  const LeaveAttachmentField({
    required this.fileName,
    required this.onAttach,
    required this.onRemove,
  });
  final String? fileName;
  final VoidCallback onAttach;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fileName == null
              ? const Color(0xFFF8F9FB)
              : const Color(0xFFEAF8F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: fileName == null
                  ? const Color(0xFFDCDDE3)
                  : const Color(0xFF8BCDB8)),
        ),
        child: Row(children: [
          Icon(
              fileName == null
                  ? Icons.attach_file_rounded
                  : Icons.check_circle_rounded,
              color: fileName == null
                  ? const Color(0xFF64748B)
                  : const Color(0xFF07966C)),
          const SizedBox(width: 8),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(fileName ?? 'Add attachment (optional)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
              Text(
                  fileName == null
                      ? 'PDF, JPG or PNG · Medical proof if needed'
                      : 'Ready to submit',
                  style:
                      TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
            ]),
          ),
          if (fileName != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 18),
            )
          else
            TextButton(onPressed: onAttach, child: Text('Browse')),
        ]),
      );
}

class _LeaveSummaryCard extends StatelessWidget {
  const _LeaveSummaryCard({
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: color.withValues(alpha: .18)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyleHelper.instance.title22BlackPlusJakartaSans.copyWith(color: color, height: 1)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
        ]),
      );
}

class _LeaveRequestCard extends StatelessWidget {
  const _LeaveRequestCard({required this.request});
  final LeaveRequest request;

  @override
  Widget build(BuildContext context) {
    final color = request.status == 'Approved'
        ? const Color(0xFF07966C)
        : request.status == 'Pending'
            ? const Color(0xFFD57912)
            : const Color(0xFFD14A45);
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE4E5E9)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
                request.status == 'Approved'
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
                color: color,
                size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(request.type,
                  style: TextStyleHelper.instance.body14BlackPlusJakartaSans),
              const SizedBox(height: 3),
              Text(
                request.days == 1
                    ? shortDate.format(request.from)
                    : '${shortDate.format(request.from)} – ${shortDate.format(request.to)}',
                style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),
              ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(request.status.toUpperCase(),
                style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: color)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _LeaveHistoryMeta(
              icon: Icons.calendar_view_day_rounded,
              text: '${request.days} ${request.days == 1 ? 'day' : 'days'}'),
          const SizedBox(width: 14),
          _LeaveHistoryMeta(
              icon: Icons.send_outlined,
              text: 'Applied ${shortDate.format(request.appliedOn)}'),
        ]),
        if (request.description.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(request.description,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF526173), height: 1.4)),
        ],
        if (request.attachmentName != null) ...[
          const SizedBox(height: 9),
          Row(children: [
            const Icon(Icons.attachment_rounded,
                color: Color(0xFF3157C8), size: 15),
            const SizedBox(width: 4),
            Expanded(
              child: Text(request.attachmentName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFF3157C8))),
            ),
          ]),
        ],
      ]),
    );
  }
}

class _LeaveHistoryMeta extends StatelessWidget {
  const _LeaveHistoryMeta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: const Color(0xFF94A3B8), size: 14),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
      ]);
}

