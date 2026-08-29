import 'package:orison_parent_app/parent/help_desk/widgets/helpdesk_shimmer.dart';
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

class HelpDeskPage extends StatefulWidget {
  const HelpDeskPage({super.key});

  @override
  State<HelpDeskPage> createState() => _HelpDeskPageState();
}

class _HelpDeskPageState extends State<HelpDeskPage> {
  static const _academicCategories = [
    'Academics & performance',
    'Attendance & leave',
    'Homework concern',
    'Fees & payments',
    'Transport service',
    'School administration',
    'Safety or wellbeing',
    'Other school concern',
  ];
  static const _appCategories = [
    'Login & OTP',
    'Payment & receipts',
    'Transport tracking',
    'Notifications',
    'Documents & downloads',
    'App crash or slowness',
    'Other app issue',
  ];
  static const _callbackTimes = [
    '9:00 AM – 12:00 PM',
    '12:00 PM – 3:00 PM',
    '4:00 PM – 6:00 PM',
  ];

  int _service = 0;
  String _academicCategory = _academicCategories.first;
  String _appCategory = _appCategories.first;
  String _callbackTime = _callbackTimes.last;
  String _priority = 'Normal';
  String? _attachmentName;
  final _details = TextEditingController();
  late final TextEditingController _parentName;
  late final TextEditingController _studentName;
  late final TextEditingController _mobile;

  @override
  void initState() {
    super.initState();
    final ready = context.read<ParentBloc>().state as ParentReady;
    _parentName = TextEditingController(text: ready.data.profile.name);
    _studentName = TextEditingController(text: ready.student.name);
    _mobile = TextEditingController(text: ready.data.profile.mobile);
  }

  @override
  void dispose() {
    _details.dispose();
    _parentName.dispose();
    _studentName.dispose();
    _mobile.dispose();
    super.dispose();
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

  void _submit() {
    final details = _details.text.trim();
    if (details.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Please explain your concern in at least 10 characters.')),
      );
      return;
    }
    final callback = _service == 0;
    if (!callback &&
        (_parentName.text.trim().isEmpty ||
            _studentName.text.trim().isEmpty ||
            _mobile.text.trim().length != 10)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Enter the parent name, student name and valid 10-digit mobile number.')),
      );
      return;
    }
    context.read<ParentBloc>().add(HelpRequestSubmitted(
          kind: callback ? 'School callback' : 'App support',
          category: callback ? _academicCategory : _appCategory,
          description: details,
          priority: callback ? 'Normal' : _priority,
          preferredTime: _callbackTime,
          attachmentName: callback ? null : _attachmentName,
          parentName: callback ? null : _parentName.text.trim(),
          studentName: callback ? null : _studentName.text.trim(),
          mobile: callback ? null : _mobile.text.trim(),
        ));
    setState(() {
      _details.clear();
      _attachmentName = null;
      _priority = 'Normal';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF6F7F9),
        appBar: AppBar(title: Text('Parent help desk')),
        body: BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {
          final ready = state as ParentReady;
          final requests = ready.data.helpRequests;
          final active = requests
              .where((item) =>
                  item.status == 'Open' || item.status == 'Pending callback')
              .length;
          final scheduled =
              requests.where((item) => item.status == 'Scheduled').length;
          final resolved =
              requests.where((item) => item.status == 'Resolved').length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              const _HelpDeskHero(),
              const SizedBox(height: 18),
              Text('How can we help?',
                  style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
              const SizedBox(height: 4),
              Text('Select the service you need',
                  style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              const SizedBox(height: 11),
              Row(children: [
                Expanded(
                  child: _HelpServiceCard(
                    selected: _service == 0,
                    icon: Icons.phone_callback_rounded,
                    title: 'School callback',
                    subtitle: 'Talk with the right school department',
                    color: const Color(0xFF3157C8),
                    onTap: () => setState(() => _service = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _HelpServiceCard(
                    selected: _service == 1,
                    icon: Icons.app_settings_alt_rounded,
                    title: 'App support',
                    subtitle: 'Raise a ticket with the Orison team',
                    color: const Color(0xFF8A43C6),
                    onTap: () => setState(() => _service = 1),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _service == 0
                    ? _AcademicCallbackForm(
                        key: const ValueKey('callback'),
                        category: _academicCategory,
                        categories: _academicCategories,
                        callbackTime: _callbackTime,
                        callbackTimes: _callbackTimes,
                        details: _details,
                        onCategoryChanged: (value) =>
                            setState(() => _academicCategory = value),
                        onTimeChanged: (value) =>
                            setState(() => _callbackTime = value),
                        onSubmit: _submit,
                      )
                    : _AppSupportForm(
                        key: const ValueKey('app-support'),
                        category: _appCategory,
                        categories: _appCategories,
                        priority: _priority,
                        details: _details,
                        attachmentName: _attachmentName,
                        parentName: _parentName,
                        studentName: _studentName,
                        mobile: _mobile,
                        callbackTime: _callbackTime,
                        callbackTimes: _callbackTimes,
                        onCategoryChanged: (value) =>
                            setState(() => _appCategory = value),
                        onPriorityChanged: (value) =>
                            setState(() => _priority = value),
                        onTimeChanged: (value) =>
                            setState(() => _callbackTime = value),
                        onAttach: _pickAttachment,
                        onRemoveAttachment: () =>
                            setState(() => _attachmentName = null),
                        onSubmit: _submit,
                      ),
              ),
              const SizedBox(height: 24),
              Text('Support overview',
                  style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
              const SizedBox(height: 11),
              Row(children: [
                Expanded(
                  child: _HelpSummaryCard(
                    value: '$active',
                    label: 'Active',
                    icon: Icons.pending_actions_rounded,
                    color: const Color(0xFFD57912),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _HelpSummaryCard(
                    value: '$scheduled',
                    label: 'Scheduled',
                    icon: Icons.event_available_rounded,
                    color: const Color(0xFF3157C8),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _HelpSummaryCard(
                    value: '$resolved',
                    label: 'Resolved',
                    icon: Icons.verified_rounded,
                    color: const Color(0xFF07966C),
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                  child: Text('Your requests',
                      style:
                          TextStyleHelper.instance.title18BlackPlusJakartaSans),
                ),
                Text('${requests.length} total',
                    style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              ]),
              const SizedBox(height: 11),
              ...requests.map((request) => _HelpRequestCard(request: request)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F7),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Row(children: [
                  Icon(Icons.access_time_rounded,
                      color: Color(0xFF32677A), size: 19),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Help desk hours: Monday–Saturday, 8:30 AM–6:00 PM. Urgent app issues are monitored continuously.',
                      style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF466573), height: 1.4),
                    ),
                  ),
                ]),
              ),
            ],
          );
        }),
      );
}

class _HelpDeskHero extends StatelessWidget {
  const _HelpDeskHero();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E2440), Color(0xFF3E4389), Color(0xFF7850B5)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF45468B).withValues(alpha: .23),
              blurRadius: 24,
              offset: const Offset(0, 11),
            ),
          ],
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white12,
            child: Icon(Icons.support_agent_rounded,
                color: Colors.white, size: 30),
          ),
          SizedBox(width: 13),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ORISON PARENT SUPPORT',
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1)),
              SizedBox(height: 4),
              Text('We’re here to help',
                  style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: Colors.white)),
              Text('Academic guidance and technical assistance',
                  style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white70)),
            ]),
          ),
          Icon(Icons.verified_user_rounded, color: Color(0xFFD2C2FF), size: 23),
        ]),
      );
}

class _HelpServiceCard extends StatelessWidget {
  const _HelpServiceCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 190),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: .08) : Colors.white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: selected ? color : const Color(0xFFE1E3E8),
              width: selected ? 1.5 : 1,
            ),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const Spacer(),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? color : const Color(0xFFB4BBC4),
                size: 18,
              ),
            ]),
            const SizedBox(height: 10),
            Text(title,
                style:
                    TextStyleHelper.instance.body12BlackPlusJakartaSans),
            const SizedBox(height: 3),
            Text(subtitle,
                maxLines: 2,
                style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.35)),
          ]),
        ),
      );
}

class _AcademicCallbackForm extends StatelessWidget {
  const _AcademicCallbackForm({
    super.key,
    required this.category,
    required this.categories,
    required this.callbackTime,
    required this.callbackTimes,
    required this.details,
    required this.onCategoryChanged,
    required this.onTimeChanged,
    required this.onSubmit,
  });
  final String category;
  final List<String> categories;
  final String callbackTime;
  final List<String> callbackTimes;
  final TextEditingController details;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onTimeChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => _HelpFormShell(
        color: const Color(0xFF3157C8),
        icon: Icons.phone_callback_rounded,
        title: 'Request a school callback',
        subtitle:
            'The relevant school team will call the registered parent number.',
        children: [
          DropdownButtonFormField<String>(
                value: category,
            decoration: const InputDecoration(
              labelText: 'Reason for callback',
              prefixIcon: Icon(Icons.account_balance_outlined),
            ),
            items: categories
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) {
              if (value != null) onCategoryChanged(value);
            },
          ),
          const SizedBox(height: 14),
          Text('Preferred callback time',
              style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
          const SizedBox(height: 8),
          ...callbackTimes.map((time) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: InkWell(
                  onTap: () => onTimeChanged(time),
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: callbackTime == time
                          ? const Color(0xFFEAF0FF)
                          : const Color(0xFFF8F9FB),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: callbackTime == time
                            ? const Color(0xFF9EB2F0)
                            : const Color(0xFFE1E3E8),
                      ),
                    ),
                    child: Row(children: [
                      Icon(Icons.schedule_rounded,
                          color: callbackTime == time
                              ? const Color(0xFF3157C8)
                              : const Color(0xFF94A3B8),
                          size: 17),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(time,
                            style: TextStyleHelper.instance.body10BoldPlusJakartaSans),
                      ),
                      Icon(
                        callbackTime == time
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: callbackTime == time
                            ? const Color(0xFF3157C8)
                            : const Color(0xFFB4BBC4),
                        size: 17,
                      ),
                    ]),
                  ),
                ),
              )),
          const SizedBox(height: 7),
          TextField(
            controller: details,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Your doubts or concerns',
              hintText: 'Explain what you would like to discuss',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.phone_iphone_rounded,
                color: Color(0xFF64748B), size: 15),
            SizedBox(width: 5),
            Text('Callback number: +91 98765 43210',
                style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          ]),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF3157C8)),
              icon: const Icon(Icons.phone_callback_rounded, size: 18),
              label: Text('Request callback'),
            ),
          ),
        ],
      );
}

class _AppSupportForm extends StatelessWidget {
  const _AppSupportForm({
    super.key,
    required this.category,
    required this.categories,
    required this.priority,
    required this.details,
    required this.attachmentName,
    required this.parentName,
    required this.studentName,
    required this.mobile,
    required this.callbackTime,
    required this.callbackTimes,
    required this.onCategoryChanged,
    required this.onPriorityChanged,
    required this.onTimeChanged,
    required this.onAttach,
    required this.onRemoveAttachment,
    required this.onSubmit,
  });
  final String category;
  final List<String> categories;
  final String priority;
  final TextEditingController details;
  final String? attachmentName;
  final TextEditingController parentName;
  final TextEditingController studentName;
  final TextEditingController mobile;
  final String callbackTime;
  final List<String> callbackTimes;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onPriorityChanged;
  final ValueChanged<String> onTimeChanged;
  final VoidCallback onAttach;
  final VoidCallback onRemoveAttachment;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => _HelpFormShell(
        color: const Color(0xFF8A43C6),
        icon: Icons.bug_report_rounded,
        title: 'Raise an Orison app ticket',
        subtitle: 'Tell our technical team where you are facing a problem.',
        children: [
          DropdownButtonFormField<String>(
                value: category,
            decoration: const InputDecoration(
              labelText: 'Where is the issue?',
              prefixIcon: Icon(Icons.app_settings_alt_rounded),
            ),
            items: categories
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) {
              if (value != null) onCategoryChanged(value);
            },
          ),
          const SizedBox(height: 14),
          Text('Parent and student details',
              style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
          const SizedBox(height: 8),
          TextField(
            controller: parentName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Parent name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: studentName,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Student name',
              prefixIcon: Icon(Icons.school_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: mobile,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'Mobile number',
              prefixText: '+91  ',
              prefixIcon: Icon(Icons.phone_iphone_rounded),
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
                value: callbackTime,
            decoration: const InputDecoration(
              labelText: 'Preferred time (if a call is required)',
              prefixIcon: Icon(Icons.schedule_rounded),
            ),
            items: callbackTimes
                .map((time) => DropdownMenuItem(value: time, child: Text(time)))
                .toList(),
            onChanged: (value) {
              if (value != null) onTimeChanged(value);
            },
          ),
          const SizedBox(height: 14),
          Text('Issue urgency',
              style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
          const SizedBox(height: 8),
          Row(children: [
            for (final item in ['Low', 'Normal', 'Urgent']) ...[
              Expanded(
                child: _PriorityChoice(
                  label: item,
                  selected: priority == item,
                  onTap: () => onPriorityChanged(item),
                ),
              ),
              if (item != 'Urgent') const SizedBox(width: 7),
            ],
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: details,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Describe the app problem',
              hintText: 'What happened, and what were you trying to do?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 11),
          LeaveAttachmentField(
            fileName: attachmentName,
            onAttach: onAttach,
            onRemove: onRemoveAttachment,
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF8A43C6)),
              icon: const Icon(Icons.confirmation_number_rounded, size: 18),
              label: Text('Raise support ticket'),
            ),
          ),
        ],
      );
}

class _HelpFormShell extends StatelessWidget {
  const _HelpFormShell({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: color.withValues(alpha: .2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .03),
              blurRadius: 15,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyleHelper.instance.body15BlackPlusJakartaSans),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                  ]),
            ),
          ]),
          const SizedBox(height: 17),
          ...children,
        ]),
      );
}

class _PriorityChoice extends StatelessWidget {
  const _PriorityChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = label == 'Urgent'
        ? const Color(0xFFD14A45)
        : label == 'Low'
            ? const Color(0xFF07966C)
            : const Color(0xFF8A43C6);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color:
              selected ? color.withValues(alpha: .1) : const Color(0xFFF8F9FB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : const Color(0xFFE1E3E8)),
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: selected ? color : const Color(0xFF64748B))),
      ),
    );
  }
}

class _HelpSummaryCard extends StatelessWidget {
  const _HelpSummaryCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });
  final String value;
  final String label;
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

class _HelpRequestCard extends StatelessWidget {
  const _HelpRequestCard({required this.request});
  final HelpRequest request;

  @override
  Widget build(BuildContext context) {
    final callback = request.kind == 'School callback';
    final color = request.status == 'Resolved'
        ? const Color(0xFF07966C)
        : request.status == 'Scheduled'
            ? const Color(0xFF3157C8)
            : const Color(0xFFD57912);
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E4E8)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color:
                  (callback ? const Color(0xFF3157C8) : const Color(0xFF8A43C6))
                      .withValues(alpha: .09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              callback
                  ? Icons.phone_callback_rounded
                  : Icons.bug_report_rounded,
              color:
                  callback ? const Color(0xFF3157C8) : const Color(0xFF8A43C6),
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(request.category,
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
              Text('${request.kind} · ${request.id}',
                  style:
                      TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(request.status.toUpperCase(),
                style: TextStyleHelper.instance.body7BlackPlusJakartaSans.copyWith(color: color)),
          ),
        ]),
        const SizedBox(height: 11),
        Text(request.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF526173), height: 1.4)),
        if (!callback && request.parentName != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFF8A43C6).withValues(alpha: .055),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${request.parentName}  ·  ${request.studentName ?? 'Student'}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF3B2A47)),
                ),
                if (request.mobile != null) ...[
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.phone_iphone_rounded,
                        size: 12, color: Color(0xFF8A43C6)),
                    const SizedBox(width: 4),
                    Text('+91 ${request.mobile}',
                        style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                  ]),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.schedule_rounded,
              color: Color(0xFF94A3B8), size: 14),
          const SizedBox(width: 4),
          Text(noticeTimeLabel(request.createdAt),
              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
          if (request.preferredTime != null) ...[
            const SizedBox(width: 12),
            const Icon(Icons.phone_in_talk_outlined,
                color: Color(0xFF3157C8), size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(request.preferredTime!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFF3157C8))),
            ),
          ] else
            const Spacer(),
          if (request.attachmentName != null)
            const Icon(Icons.attachment_rounded,
                color: Color(0xFF8A43C6), size: 15),
        ]),
      ]),
    );
  }
}

