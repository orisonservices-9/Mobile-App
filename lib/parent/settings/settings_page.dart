import 'package:orison_parent_app/parent/settings/widgets/parent_settings_shimmer.dart';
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

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool pushNotifications;
  late bool whatsAppUpdates;
  late bool emailUpdates;
  late String preferredLanguage;

  @override
  void initState() {
    super.initState();
    final profile =
        (context.read<ParentBloc>().state as ParentReady).data.profile;
    pushNotifications = profile.pushNotifications;
    whatsAppUpdates = profile.whatsAppUpdates;
    emailUpdates = profile.emailUpdates;
    preferredLanguage = profile.preferredLanguage;
  }

  void _persistPreferences() {
    final profile =
        (context.read<ParentBloc>().state as ParentReady).data.profile;
    context.read<ParentBloc>().add(ProfileSaved(profile.copyWith(
          pushNotifications: pushNotifications,
          whatsAppUpdates: whatsAppUpdates,
          emailUpdates: emailUpdates,
          preferredLanguage: preferredLanguage,
        )));
  }

  Future<void> _chooseLanguage() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Preferred language',
                  style: TextStyleHelper.instance.title19BlackPlusJakartaSans),
            ),
            const SizedBox(height: 10),
            for (final language in ['English', 'Telugu', 'Hindi'])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: language == preferredLanguage
                      ? const Color(0xFFC4141B)
                      : const Color(0xFFF1F2F4),
                  child: Icon(Icons.translate_rounded,
                      color: language == preferredLanguage
                          ? Colors.white
                          : const Color(0xFF64748B)),
                ),
                title: Text(language,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: language == preferredLanguage
                    ? const Icon(Icons.check_circle_rounded,
                        color: Color(0xFFC4141B))
                    : null,
                onTap: () => Navigator.pop(context, language),
              ),
          ]),
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => preferredLanguage = selected);
      _persistPreferences();
    }
  }

  void _showInformation({required String title, required String body}) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 3, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFC4141B).withValues(alpha: .09),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.shield_outlined,
                  color: Color(0xFFC4141B), size: 26),
            ),
            const SizedBox(height: 13),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    TextStyleHelper.instance.title19BlackPlusJakartaSans),
            const SizedBox(height: 8),
            Text(body,
                textAlign: TextAlign.center,
                style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.55)),
            const SizedBox(height: 17),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Got it'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final logout = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFFFFECEC),
              child: Icon(Icons.logout_rounded,
                  color: Color(0xFFC4141B), size: 27),
            ),
            const SizedBox(height: 13),
            Text('Log out of Orison?',
                style: TextStyleHelper.instance.title20BlackPlusJakartaSans),
            const SizedBox(height: 6),
            Text(
              'You will need your registered mobile number and OTP to sign in again.',
              textAlign: TextAlign.center,
              style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.45),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text('Stay logged in'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text('Log out'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
    if (logout == true && mounted) {
      context.read<AuthBloc>().add(SignedOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    final parentState = context.watch<ParentBloc>().state;
    if (parentState is! ParentReady) {
      return Scaffold(
        appBar: AppBar(title: Text('Settings')),
        body: const ParentSettingsShimmer(),
      );
    }
    final ready = parentState;
    final profile = ready.data.profile;
    final mobile = profile.mobile.length >= 4
        ? '••••••${profile.mobile.substring(profile.mobile.length - 4)}'
        : profile.mobile;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(title: Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 34),
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1B1C22), Color(0xFF4A2229)],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3A2227).withValues(alpha: .2),
                  blurRadius: 21,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(profile.name.characters.first.toUpperCase(),
                    style: TextStyleHelper.instance.title23BlackPlusJakartaSans.copyWith(color: Colors.white)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white)),
                      const SizedBox(height: 3),
                      Text('${profile.relationship} · $mobile',
                          style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white60)),
                      const SizedBox(height: 7),
                      Text('Viewing ${ready.student.name}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFFFFC4C8))),
                    ]),
              ),
              IconButton(
                tooltip: 'Edit parent profile',
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProfilePage())),
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ]),
          ),
          const SizedBox(height: 23),
          const _SettingsSectionTitle('Account & family'),
          const SizedBox(height: 9),
          _SettingsPanel(children: [
            _SettingsAction(
              icon: Icons.person_outline_rounded,
              color: const Color(0xFF8A43C6),
              title: 'Parent profile',
              subtitle: 'Personal, contact and emergency details',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProfilePage())),
            ),
            _SettingsAction(
              icon: Icons.family_restroom_rounded,
              color: const Color(0xFF3157C8),
              title: 'Linked children',
              subtitle: '${ready.data.students.length} students connected',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProfilePage())),
            ),
          ]),
          const SizedBox(height: 21),
          const _SettingsSectionTitle('Communication preferences'),
          const SizedBox(height: 9),
          _SettingsPanel(children: [
            _SettingsSwitch(
              icon: Icons.notifications_active_outlined,
              color: const Color(0xFFC4141B),
              title: 'App notifications',
              subtitle: 'Attendance, notices and school alerts',
              value: pushNotifications,
              onChanged: (value) {
                setState(() => pushNotifications = value);
                _persistPreferences();
              },
            ),
            _SettingsSwitch(
              icon: Icons.chat_outlined,
              color: const Color(0xFF07966C),
              title: 'WhatsApp updates',
              subtitle: 'Fee reminders and urgent messages',
              value: whatsAppUpdates,
              onChanged: (value) {
                setState(() => whatsAppUpdates = value);
                _persistPreferences();
              },
            ),
            _SettingsSwitch(
              icon: Icons.alternate_email_rounded,
              color: const Color(0xFF3157C8),
              title: 'Email updates',
              subtitle: 'Reports, receipts and newsletters',
              value: emailUpdates,
              onChanged: (value) {
                setState(() => emailUpdates = value);
                _persistPreferences();
              },
            ),
            _SettingsAction(
              icon: Icons.language_rounded,
              color: const Color(0xFFE56B38),
              title: 'Communication language',
              subtitle: 'School updates · $preferredLanguage',
              value: preferredLanguage,
              onTap: _chooseLanguage,
            ),
          ]),
          const SizedBox(height: 21),
          const _SettingsSectionTitle('Support & privacy'),
          const SizedBox(height: 9),
          _SettingsPanel(children: [
            _SettingsAction(
              icon: Icons.support_agent_rounded,
              color: const Color(0xFF475569),
              title: 'Help desk',
              subtitle: 'School callback or Orison app support',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const HelpDeskPage())),
            ),
            _SettingsAction(
              icon: Icons.shield_outlined,
              color: const Color(0xFF07966C),
              title: 'Privacy & data',
              subtitle: 'How parent and student information is protected',
              onTap: () => _showInformation(
                title: 'Privacy & data',
                body:
                    'Your parent and student information is used only to provide authorized school services. Payment proofs, contact details and academic records remain linked to your verified family account.',
              ),
            ),
            _SettingsAction(
              icon: Icons.info_outline_rounded,
              color: const Color(0xFF64748B),
              title: 'About Orison Parent',
              subtitle: 'Version 1.0.0 · Parent ERP',
              onTap: () => _showInformation(
                title: 'Orison Parent',
                body:
                    'A secure parent experience for academics, attendance, fees, transport and school communication. Version 1.0.0.',
              ),
            ),
          ]),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: _confirmLogout,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFC4141B),
              side: const BorderSide(color: Color(0xFFF0B6B9)),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: Text('Log out of this account',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          Text('ORISON · Secure parent access',
              textAlign: TextAlign.center,
              style: TextStyleHelper.instance.body8BoldPlusJakartaSans.copyWith(color: Color(0xFF94A3B8), letterSpacing: .8)),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(title,
      style: TextStyleHelper.instance.body15BlackPlusJakartaSans);
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFE3E5E8)),
        ),
        child: Column(
          children: children.indexed
              .expand((entry) => [
                    entry.$2,
                    if (entry.$1 != children.length - 1)
                      const Divider(height: 1, indent: 62),
                  ])
              .toList(),
        ),
      );
}

class _SettingsAction extends StatelessWidget {
  const _SettingsAction({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
        leading: Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .09),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title,
            style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans),
        subtitle: Text(subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF7B8796))),
        trailing: value == null
            ? const Icon(Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8), size: 19)
            : Row(mainAxisSize: MainAxisSize.min, children: [
                Text(value!,
                    style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: color)),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8), size: 19),
              ]),
        onTap: onTap,
      );
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
        leading: Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .09),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title,
            style: TextStyleHelper.instance.body12ExtraBoldPlusJakartaSans),
        subtitle: Text(subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF7B8796))),
        trailing: Switch.adaptive(value: value, onChanged: onChanged),
      );
}

