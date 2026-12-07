import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../look.dart';
import '../services/app_settings.dart';

const _lookNames = {'minimal': 'Minimal', 'classic': 'Classic', 'custom': 'Custom'};
const _lookNotes = {
  'minimal': 'Black, white and soft greys. Calm and easy to read.',
  'classic': 'The earlier colourful Orison look with indigo banners.',
  'custom': 'Your school colour and banner gradient.',
};

String lookLabel() => tr(_lookNames[AppSettings.instance.uiStyle] ?? 'Minimal');

/// Opens the look picker. Choices are previewed in the sheet and applied with "Apply look";
/// the app then redraws with the new colours.
Future<void> showLookPicker(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => const _LookPickerSheet(),
    );

class _LookPickerSheet extends StatefulWidget {
  const _LookPickerSheet();

  @override
  State<_LookPickerSheet> createState() => _LookPickerSheetState();
}

class _LookPickerSheetState extends State<_LookPickerSheet> {
  final settings = AppSettings.instance;
  late String style = settings.uiStyle;
  late int accent = settings.customAccent;
  late int gradient = settings.customGradient;

  List<Color> _hero(String s) => switch (s) {
        'classic' => const [Color(0xFF0F1736), Color(0xFF4338CA)],
        'custom' => kLookGradients[gradient].colors(AppLook.readable(Color(accent))),
        _ => const [Color(0xFF15151A), Color(0xFF2B2B33)],
      };
  Color _accent(String s) => switch (s) {
        'classic' => AppLook.classicPrimary,
        'custom' => AppLook.readable(Color(accent)),
        _ => AppLook.ink,
      };

  Future<void> _apply() async {
    Navigator.pop(context);
    await settings.setCustomAccent(accent);
    await settings.setCustomGradient(gradient);
    await settings.setUiStyle(style);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('App look'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(tr('Same choices as the school website. Saved on this phone.'),
                style: const TextStyle(color: Color(0xFF6B6B75), fontSize: 13)),
            const SizedBox(height: 16),
            for (final s in ['minimal', 'classic', 'custom']) ...[
              _LookCard(
                title: tr(_lookNames[s]!),
                note: tr(_lookNotes[s]!),
                selected: style == s,
                hero: _hero(s),
                accent: _accent(s),
                onTap: () => setState(() => style = s),
              ),
              const SizedBox(height: 10),
            ],
            if (style == 'custom') ...[
              const SizedBox(height: 8),
              Text(tr('School colour'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final c in kLookAccents)
                  _Swatch(
                    selected: accent == c,
                    decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle),
                    onTap: () => setState(() => accent = c),
                  ),
              ]),
              const SizedBox(height: 18),
              Text(tr('Banner gradient'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (var i = 0; i < kLookGradients.length; i++)
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    _Swatch(
                      selected: gradient == i,
                      wide: true,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(colors: kLookGradients[i].colors(AppLook.readable(Color(accent)))),
                      ),
                      onTap: () => setState(() => gradient = i),
                    ),
                    const SizedBox(height: 4),
                    Text(tr(kLookGradients[i].name), style: const TextStyle(fontSize: 11, color: Color(0xFF55555F))),
                  ]),
              ]),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: _accent(style), minimumSize: const Size.fromHeight(52)),
                onPressed: _apply,
                child: Text(tr('Apply look'), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      );
}

class _LookCard extends StatelessWidget {
  const _LookCard({required this.title, required this.note, required this.selected, required this.hero, required this.accent, required this.onTap});
  final String title;
  final String note;
  final bool selected;
  final List<Color> hero;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? const Color(0xFF15151A) : const Color(0xFFE4E4E8), width: selected ? 2 : 1),
          ),
          child: Row(children: [
            // Small preview: banner + accent button
            Container(
              width: 74,
              height: 58,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: const Color(0xFFF3F3F5), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), gradient: LinearGradient(colors: hero)))),
                const SizedBox(height: 5),
                Container(width: 26, height: 8, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(9))),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(note, style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B6B75), height: 1.3)),
              ]),
            ),
            Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? const Color(0xFF15151A) : const Color(0xFFB4B4BC)),
          ]),
        ),
      );
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.selected, required this.decoration, required this.onTap, this.wide = false});
  final bool selected;
  final BoxDecoration decoration;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: wide ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: wide ? BorderRadius.circular(15) : null,
            border: Border.all(color: selected ? const Color(0xFF15151A) : Colors.transparent, width: 2),
          ),
          child: Container(
            width: wide ? 64 : 34,
            height: wide ? 40 : 34,
            decoration: decoration,
            child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
          ),
        ),
      );
}
