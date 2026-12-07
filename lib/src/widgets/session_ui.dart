import 'package:flutter/material.dart';
import '../l10n/strings.dart';

/// Greeting that follows the phone's clock: morning before 12, afternoon before 5 pm, evening after.
String greetingText([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour < 12) return tr('Good morning');
  if (hour < 17) return tr('Good afternoon');
  return tr('Good evening');
}

/// One logout confirmation used by every role, so parents, teachers and leaders see the same step.
Future<bool> confirmLogout(BuildContext context) async {
  final scheme = Theme.of(context).colorScheme;
  final result = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: scheme.primary.withValues(alpha: .1),
            child: Icon(Icons.logout_rounded, color: scheme.primary, size: 27),
          ),
          const SizedBox(height: 13),
          Text(tr('Log out of Orison?'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(
            tr('You will need your registered mobile number and OTP to sign in again.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => Navigator.pop(sheet, false),
                    child: Text(tr('Stay logged in')))),
            const SizedBox(width: 10),
            Expanded(
                child: FilledButton(
                    onPressed: () => Navigator.pop(sheet, true),
                    child: Text(tr('Log out')))),
          ]),
        ]),
      ),
    ),
  );
  return result == true;
}

/// Closes every open page (Settings and anything above it) so the sign-in screen shows after logout.
void closeAllPages(BuildContext context) =>
    Navigator.of(context).popUntil((route) => route.isFirst);
