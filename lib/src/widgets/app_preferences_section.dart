import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/app_settings.dart';
import '../services/biometric_service.dart';
import '../services/notification_service.dart';
import 'look_picker.dart';

/// Shared settings block for Parent, Teacher and Director: language, dark mode,
/// phone notifications and fingerprint unlock.
class AppPreferencesSection extends StatefulWidget {
  const AppPreferencesSection({super.key});

  @override
  State<AppPreferencesSection> createState() => _AppPreferencesSectionState();
}

class _AppPreferencesSectionState extends State<AppPreferencesSection> {
  bool? biometricAvailable;

  @override
  void initState() {
    super.initState();
    BiometricService.isAvailable().then((value) {
      if (mounted) setState(() => biometricAvailable = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Column(children: [
        ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: Text(tr('App look'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          subtitle: Text(lookLabel()),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showLookPicker(context),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.translate_rounded),
          title: Text(tr('App language'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          subtitle: Text(kLanguages[settings.languageCode] ?? 'English'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () async {
            final code = await showModalBottomSheet<String>(
              context: context,
              showDragHandle: true,
              builder: (sheetContext) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (final entry in kLanguages.entries)
                    ListTile(
                      title: Text(entry.value,
                          style: const TextStyle(fontSize: 16)),
                      trailing: entry.key == settings.languageCode
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => Navigator.pop(sheetContext, entry.key),
                    ),
                  const SizedBox(height: 12),
                ]),
              ),
            );
            if (code != null) await settings.setLanguageCode(code);
          },
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.dark_mode_rounded),
              const SizedBox(width: 16),
              Text(tr('Dark mode'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: 'system',
                    label: Text(tr('Same as phone'),
                        style: const TextStyle(fontSize: 12))),
                ButtonSegment(
                    value: 'light',
                    label: Text(tr('Light'),
                        style: const TextStyle(fontSize: 12))),
                ButtonSegment(
                    value: 'dark',
                    label:
                        Text(tr('Dark'), style: const TextStyle(fontSize: 12))),
              ],
              selected: {settings.themeChoice},
              onSelectionChanged: (value) =>
                  settings.setThemeChoice(value.first),
            )),
          ]),
        ),
        const Divider(height: 1),
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_rounded),
          title: Text(tr('Phone notifications'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          subtitle: Text(tr('Attendance, homework, fees and notices')),
          value: settings.notificationsEnabled,
          onChanged: (value) async {
            await settings.setNotificationsEnabled(value);
            if (value) await NotificationService.requestPermission();
            if (mounted) setState(() {});
          },
        ),
        if (biometricAvailable ?? false) ...[
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint_rounded),
            title: Text(tr('Fingerprint / Face ID unlock'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            subtitle: Text(tr('Open the app without a new OTP')),
            value: settings.biometricEnabled,
            onChanged: (value) async {
              if (value &&
                  !await BiometricService.unlock(
                      tr('Fingerprint / Face ID unlock'))) {
                return;
              }
              await settings.setBiometricEnabled(value);
              if (mounted) setState(() {});
            },
          ),
        ],
      ]),
    );
  }
}
