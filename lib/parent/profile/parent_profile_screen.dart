import 'package:orison_parent_app/parent/profile/widgets/profile_shimmer.dart';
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

typedef ParentProfileScreen = ProfilePage;
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController name;
  late final TextEditingController mobile;
  late final TextEditingController alternateMobile;
  late final TextEditingController email;
  late final TextEditingController occupation;
  late final TextEditingController address;
  late final TextEditingController emergencyName;
  late final TextEditingController emergencyMobile;
  late String relationship;
  late String preferredLanguage;
  late bool pushNotifications;
  late bool whatsAppUpdates;
  late bool emailUpdates;

  @override
  void initState() {
    super.initState();
    final p = (context.read<ParentBloc>().state as ParentReady).data.profile;
    name = TextEditingController(text: p.name);
    mobile = TextEditingController(text: p.mobile);
    alternateMobile = TextEditingController(text: p.alternateMobile);
    email = TextEditingController(text: p.email);
    occupation = TextEditingController(text: p.occupation);
    address = TextEditingController(text: p.address);
    emergencyName = TextEditingController(text: p.emergencyName);
    emergencyMobile = TextEditingController(text: p.emergencyMobile);
    relationship = p.relationship;
    preferredLanguage = p.preferredLanguage;
    pushNotifications = p.pushNotifications;
    whatsAppUpdates = p.whatsAppUpdates;
    emailUpdates = p.emailUpdates;
  }

  @override
  void dispose() {
    name.dispose();
    mobile.dispose();
    alternateMobile.dispose();
    email.dispose();
    occupation.dispose();
    address.dispose();
    emergencyName.dispose();
    emergencyMobile.dispose();
    super.dispose();
  }

  void _save() {
    if (name.text.trim().isEmpty || mobile.text.trim().length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Enter a parent name and valid 10-digit mobile number.')));
      return;
    }
    context.read<ParentBloc>().add(ProfileSaved(ParentProfile(
          name: name.text.trim(),
          mobile: mobile.text.trim(),
          email: email.text.trim(),
          address: address.text.trim(),
          relationship: relationship,
          occupation: occupation.text.trim(),
          alternateMobile: alternateMobile.text.trim(),
          emergencyName: emergencyName.text.trim(),
          emergencyMobile: emergencyMobile.text.trim(),
          preferredLanguage: preferredLanguage,
          pushNotifications: pushNotifications,
          whatsAppUpdates: whatsAppUpdates,
          emailUpdates: emailUpdates,
        )));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ParentBloc>().state as ParentReady;
    return Scaffold(
      appBar: AppBar(
        title: Text('Parent profile'),
        actions: [
          TextButton(onPressed: _save, child: Text('Save')),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF19191D), Color(0xFF591016)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    name.text.trim().characters.first.toUpperCase(),
                    style: TextStyleHelper.instance.heading27BlackPlusJakartaSans.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyleHelper.instance.title20ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
                      const SizedBox(height: 3),
                      Text('$relationship · Primary guardian',
                          style: const TextStyle(color: Colors.white60)),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Icon(Icons.verified_rounded,
                              color: Color(0xFF7CE7B1), size: 16),
                          SizedBox(width: 5),
                          Text('Verified parent',
                              style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: Color(0xFFB8F4D4))),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('FAMILY ID',
                        style: TextStyleHelper.instance.body8RegularPlusJakartaSans.copyWith(color: Colors.white38, letterSpacing: 1)),
                    SizedBox(height: 3),
                    Text('OR-FM-1042',
                        style: TextStyleHelper.instance.body11BoldPlusJakartaSans.copyWith(color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _ProfileSectionTitle(
              icon: Icons.badge_outlined, title: 'Personal details'),
          const SizedBox(height: 9),
          _ProfileSection(
            children: [
              _ProfileField(
                  controller: name,
                  label: 'Full name',
                  icon: Icons.person_outline),
              DropdownButtonFormField<String>(
                value: relationship,
                decoration: const InputDecoration(
                    labelText: 'Relationship to student',
                    prefixIcon: Icon(Icons.family_restroom_outlined)),
                items: const ['Mother', 'Father', 'Guardian']
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => relationship = value);
                },
              ),
              _ProfileField(
                  controller: occupation,
                  label: 'Occupation',
                  icon: Icons.work_outline),
            ],
          ),
          const SizedBox(height: 20),
          const _ProfileSectionTitle(
              icon: Icons.contact_phone_outlined, title: 'Contact information'),
          const SizedBox(height: 9),
          _ProfileSection(
            children: [
              _ProfileField(
                controller: mobile,
                label: 'Primary mobile',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                suffix: const Icon(Icons.verified_rounded,
                    color: Color(0xFF16A36A), size: 19),
              ),
              _ProfileField(
                controller: alternateMobile,
                label: 'Alternate mobile',
                icon: Icons.phone_iphone_outlined,
                keyboardType: TextInputType.phone,
              ),
              _ProfileField(
                controller: email,
                label: 'Email address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              _ProfileField(
                controller: address,
                label: 'Residential address',
                icon: Icons.home_outlined,
                maxLines: 3,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _ProfileSectionTitle(
              icon: Icons.emergency_outlined, title: 'Emergency contact'),
          const SizedBox(height: 9),
          _ProfileSection(
            children: [
              _ProfileField(
                  controller: emergencyName,
                  label: 'Contact name',
                  icon: Icons.person_outline),
              _ProfileField(
                controller: emergencyMobile,
                label: 'Emergency mobile',
                icon: Icons.call_outlined,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _ProfileSectionTitle(
              icon: Icons.school_outlined, title: 'Linked children'),
          const SizedBox(height: 9),
          Card(
            child: Column(
              children: state.data.students.indexed.map((entry) {
                final child = entry.$2;
                return Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFFFE9E9),
                        child: Text(child.name.characters.first,
                            style: const TextStyle(
                                color: orisonRed, fontWeight: FontWeight.w800)),
                      ),
                      title: Text(child.name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${child.className} · Roll ${child.roll}'),
                      trailing: const Icon(Icons.verified_user_outlined,
                          color: Colors.green),
                    ),
                    if (entry.$1 != state.data.students.length - 1)
                      const Divider(height: 1, indent: 72),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          const _ProfileSectionTitle(
              icon: Icons.tune_outlined, title: 'Communication preferences'),
          const SizedBox(height: 9),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 5),
                  child: DropdownButtonFormField<String>(
                value: preferredLanguage,
                    decoration: const InputDecoration(
                        labelText: 'Preferred language',
                        prefixIcon: Icon(Icons.language_outlined)),
                    items: const ['English', 'Telugu', 'Hindi']
                        .map((value) =>
                            DropdownMenuItem(value: value, child: Text(value)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => preferredLanguage = value);
                      }
                    },
                  ),
                ),
                SwitchListTile.adaptive(
                  value: pushNotifications,
                  onChanged: (value) =>
                      setState(() => pushNotifications = value),
                  title: Text('App notifications'),
                  subtitle: Text('Notices, attendance and school alerts'),
                ),
                SwitchListTile.adaptive(
                  value: whatsAppUpdates,
                  onChanged: (value) => setState(() => whatsAppUpdates = value),
                  title: Text('WhatsApp updates'),
                  subtitle: Text('Fee reminders and urgent messages'),
                ),
                SwitchListTile.adaptive(
                  value: emailUpdates,
                  onChanged: (value) => setState(() => emailUpdates = value),
                  title: Text('Email updates'),
                  subtitle: Text('Reports, receipts and newsletters'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text('Save profile changes'),
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionTitle extends StatelessWidget {
  const _ProfileSectionTitle({required this.icon, required this.title});
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 19, color: orisonRed),
          const SizedBox(width: 8),
          Text(title,
              style:
                  TextStyleHelper.instance.body16ExtraBoldPlusJakartaSans),
        ],
      );
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      );
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.suffix,
  });
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final Widget? suffix;
  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: suffix,
        ),
      );
}

