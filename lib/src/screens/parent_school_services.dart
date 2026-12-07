import 'package:flutter/material.dart';
import '../school_brand.dart';
import '../look.dart';
import 'package:intl/intl.dart';

import '../l10n/strings.dart';
import '../models/models.dart';

/// Parent-side screens for the school services managed on the ERP web:
/// APAAR ID, digital ID card, certificates, library, hostel, events gallery
/// and surveys. Demo records live in [ParentServicesStore] until the parent
/// API endpoints for these modules are connected.

Color get _indigo => SchoolBrand.primary;
const _violet = Color(0xFF7C3AED);
const _ink = Color(0xFF172033);
const _muted = Color(0xFF68758A);
const _line = Color(0xFFE5E9F0);
const _green = Color(0xFF059669);
const _amber = Color(0xFFD97706);
const _red = Color(0xFFDC2626);

String _d(DateTime d) => DateFormat('d MMM yyyy').format(d);

/* ------------------------------------------------------------------ */
/* Demo data store (replace with API calls)                            */
/* ------------------------------------------------------------------ */
class CertificateRequest {
  CertificateRequest(this.id, this.type, this.purpose, this.requestedOn, this.status);
  final String id;
  final String type;
  final String purpose;
  final DateTime requestedOn;
  String status; // Requested → Approved → Ready to collect
}

class Outpass {
  Outpass(this.id, this.from, this.to, this.reason, this.status);
  final String id;
  final DateTime from;
  final DateTime to;
  final String reason;
  String status;
}

class Survey {
  Survey(this.id, this.title, this.questions, {this.done = false});
  final String id;
  final String title;
  final List<String> questions;
  bool done;
}

class ParentServicesStore extends ChangeNotifier {
  ParentServicesStore._();
  static final instance = ParentServicesStore._();

  // APAAR: 0 consent pending, 1 school verifying, 2 generated, 3 in DigiLocker
  int apaarStage = 0;
  String pen = '27154301405';
  String apaarId = '';

  final certificates = <CertificateRequest>[
    CertificateRequest('CR-1042', 'Bonafide Certificate', 'Bank account opening',
        DateTime.now().subtract(const Duration(days: 9)), 'Ready to collect'),
  ];

  final outpasses = <Outpass>[
    Outpass('OP-311', DateTime.now().subtract(const Duration(days: 12)),
        DateTime.now().subtract(const Duration(days: 10)), 'Family function', 'Approved'),
  ];

  final surveys = <Survey>[
    Survey('SV-1', 'Term 1 parent satisfaction', [
      'How happy are you with teaching quality?',
      'How well does the school communicate with you?',
      'How safe and clean is the campus?',
      'How easy is the Orison app to use?',
    ]),
    Survey('SV-2', 'PTM feedback — October', [
      'Was the PTM slot timing convenient?',
      'Did teachers explain your child\'s progress clearly?',
    ]),
  ];

  void giveApaarConsent() {
    apaarStage = 1;
    notifyListeners();
    // Demo: the school verifies and UDISE+ generates the ID shortly after.
    Future<void>.delayed(const Duration(seconds: 4), () {
      apaarStage = 2;
      apaarId = '4815 2306 7719';
      notifyListeners();
    });
  }

  void requestCertificate(String type, String purpose) {
    final request = CertificateRequest('CR-${1043 + certificates.length}', type, purpose, DateTime.now(), 'Requested');
    certificates.insert(0, request);
    notifyListeners();
    // Stays "Requested" until the school office approves it on the website
    // (Certificates → Requests from parents). No automatic approval.
  }

  void requestOutpass(DateTime from, DateTime to, String reason) {
    outpasses.insert(0, Outpass('OP-${312 + outpasses.length}', from, to, reason, 'Pending warden approval'));
    notifyListeners();
  }

  void completeSurvey(Survey survey) {
    survey.done = true;
    notifyListeners();
  }
}

/* ------------------------------------------------------------------ */
/* Shared building blocks                                              */
/* ------------------------------------------------------------------ */
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children, this.action});
  final String title;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF6F7FB),
        appBar: AppBar(title: Text(title)),
        floatingActionButton: action,
        body: ListenableBuilder(
          listenable: ParentServicesStore.instance,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
            children: children,
          ),
        ),
      );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.icon, required this.title, required this.subtitle, this.trailing});
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppLook.gradient(AppLook.gradient(LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1E1B4B), _indigo, _violet]))),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: _indigo.withValues(alpha: .25), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        child: Row(children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 13.5, height: 1.35)),
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 14),
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _line),
          boxShadow: const [BoxShadow(color: Color(0x0D0F172A), blurRadius: 18, offset: Offset(0, 8))],
        ),
        child: child,
      );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(30)),
        child: Text(text, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w800)),
      );
}

Color _statusColor(String s) => s.startsWith('Ready') || s == 'Approved' || s == 'Completed'
    ? _green
    : s.startsWith('Pending') || s == 'Requested'
        ? _amber
        : s == 'Rejected' || s.startsWith('Overdue')
            ? _red
            : _indigo;

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 2, left: 2),
        child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _ink)),
      );
}

void _toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

/* ------------------------------------------------------------------ */
/* APAAR ID                                                            */
/* ------------------------------------------------------------------ */
class ParentApaarPage extends StatelessWidget {
  const ParentApaarPage({required this.student, super.key});
  final Student student;

  @override
  Widget build(BuildContext context) {
    final store = ParentServicesStore.instance;
    final steps = [
      (tr('Parent consent'), tr('You allow the school to create the ID')),
      (tr('School verification'), tr('Name, date of birth and parents\' names are checked')),
      (tr('APAAR ID generated'), tr('Created on UDISE+ from your child\'s PEN')),
      (tr('Available in DigiLocker'), tr('Marks and certificates stay with your child for life')),
    ];
    return _Page(title: tr('APAAR ID'), children: [
      _Hero(
        icon: Icons.badge_rounded,
        title: tr('APAAR · One Nation, One Student ID'),
        subtitle: tr('A 12-digit lifelong academic ID for your child under NEP 2020. It is created only with your consent.'),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(student.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _ink)),
                Text(student.className, style: const TextStyle(fontSize: 13.5, color: _muted)),
              ]),
            ),
            _Pill(store.apaarStage >= 2 ? tr('Generated') : store.apaarStage == 1 ? tr('In progress') : tr('Consent needed'),
                store.apaarStage >= 2 ? _green : store.apaarStage == 1 ? _indigo : _amber),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _IdBox(label: 'PEN (UDISE+)', value: store.pen)),
            const SizedBox(width: 10),
            Expanded(child: _IdBox(label: 'APAAR ID', value: store.apaarId.isEmpty ? '— — —' : store.apaarId, highlight: store.apaarId.isNotEmpty)),
          ]),
        ]),
      ),
      _Card(
        child: Column(children: [
          for (var i = 0; i < steps.length; i++)
            _Step(
              index: i,
              title: steps[i].$1,
              subtitle: steps[i].$2,
              state: i < store.apaarStage + (store.apaarStage >= 1 ? 1 : 0)
                  ? _StepState.done
                  : i == store.apaarStage + (store.apaarStage >= 1 ? 1 : 0)
                      ? _StepState.current
                      : _StepState.todo,
              last: i == steps.length - 1,
            ),
        ]),
      ),
      if (store.apaarStage == 0)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: _indigo, minimumSize: const Size.fromHeight(54)),
            onPressed: () => _consent(context),
            icon: const Icon(Icons.verified_rounded),
            label: Text(tr('Give consent for APAAR ID'), style: const TextStyle(fontSize: 16)),
          ),
        ),
      const _Section('FAQ'),
      _Faq(tr('Is APAAR compulsory?'), tr('It is voluntary. The school can create it only after you give consent, and you can withdraw consent later.')),
      _Faq(tr('What is PEN?'), tr('The Permanent Education Number that UDISE+ gives every school student. APAAR is created from it.')),
      _Faq(tr('Where can I see it?'), tr('Once generated, the ID appears here and in your child\'s DigiLocker account.')),
    ]);
  }

  Future<void> _consent(BuildContext context) async {
    var agreed = false;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Consent for APAAR ID'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(
              tr('I allow the school to share my child\'s name, date of birth, gender, parents\' names and Aadhaar-verified details with the UDISE+ portal to create an APAAR ID. I understand I can withdraw this consent at any time.'),
              style: const TextStyle(fontSize: 14.5, height: 1.5, color: _muted),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: agreed,
              onChanged: (v) => setSheet(() => agreed = v ?? false),
              title: Text(tr('I am the parent / guardian and I agree'), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _indigo, minimumSize: const Size.fromHeight(52)),
              onPressed: agreed ? () => Navigator.pop(sheet, true) : null,
              child: Text(tr('Submit consent')),
            ),
          ]),
        ),
      ),
    );
    if (ok == true) {
      ParentServicesStore.instance.giveApaarConsent();
      if (context.mounted) _toast(context, tr('Consent sent to school'));
    }
  }
}

class _IdBox extends StatelessWidget {
  const _IdBox({required this.label, required this.value, this.highlight = false});
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: highlight ? _indigo.withValues(alpha: .07) : const Color(0xFFF6F7FB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: highlight ? _indigo.withValues(alpha: .3) : _line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, color: _muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: highlight ? _indigo : _ink, letterSpacing: .5)),
        ]),
      );
}

enum _StepState { done, current, todo }

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.title, required this.subtitle, required this.state, required this.last});
  final int index;
  final String title;
  final String subtitle;
  final _StepState state;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = state == _StepState.done ? _green : state == _StepState.current ? _indigo : const Color(0xFFCBD5E1);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Center(
              child: state == _StepState.done
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                  : Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ),
          if (!last) Expanded(child: Container(width: 2, color: color.withValues(alpha: .4))),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 18, top: 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: state == _StepState.todo ? _muted : _ink)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 13, color: _muted, height: 1.35)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Faq extends StatelessWidget {
  const _Faq(this.q, this.a);
  final String q;
  final String a;

  @override
  Widget build(BuildContext context) => _Card(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            title: Text(q, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            children: [Text(a, style: const TextStyle(fontSize: 14, color: _muted, height: 1.45))],
          ),
        ),
      );
}

/* ------------------------------------------------------------------ */
/* Digital ID card                                                     */
/* ------------------------------------------------------------------ */
class ParentIdCardPage extends StatelessWidget {
  const ParentIdCardPage({required this.student, required this.parentMobile, super.key});
  final Student student;
  final String parentMobile;

  @override
  Widget build(BuildContext context) {
    final store = ParentServicesStore.instance;
    final year = DateTime.now().year;
    return _Page(title: tr('Digital ID card'), children: [
      const SizedBox(height: 6),
      AspectRatio(
        aspectRatio: 0.63,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: Colors.white,
            border: Border.all(color: _line),
            boxShadow: [BoxShadow(color: _indigo.withValues(alpha: .18), blurRadius: 30, offset: const Offset(0, 16))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 46),
              decoration: BoxDecoration(gradient: AppLook.gradient(AppLook.gradient(LinearGradient(colors: [Color(0xFF1E1B4B), _indigo, _violet])))),
              child: Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text('O', style: TextStyle(color: _indigo, fontSize: 20, fontWeight: FontWeight.w900))),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('ORISON INTERNATIONAL SCHOOL',
                        style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900, letterSpacing: .4)),
                    Text('Main Campus · $year–${(year + 1) % 100}', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 12)),
                  ]),
                ),
              ]),
            ),
            Transform.translate(
              offset: const Offset(0, -36),
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 5),
                ),
                child: Center(
                  child: Text(student.name.substring(0, 1),
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: _indigo)),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -26),
              child: Column(children: [
                Text(student.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: _ink)),
                const SizedBox(height: 4),
                _Pill(student.className, _indigo),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(children: [
                  _IdRow('Admission no', student.id),
                  _IdRow('Roll no', student.roll),
                  _IdRow('APAAR ID', store.apaarId.isEmpty ? tr('Pending') : store.apaarId),
                  _IdRow('PEN', store.pen),
                  _IdRow(tr('Parent mobile'), '+91 $parentMobile'),
                  _IdRow(tr('Valid till'), '31 Mar ${year + 1}'),
                ]),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              color: const Color(0xFFF1F2FA),
              child: Text(tr('Show this card at the gate, library and school events'),
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: _muted)),
            ),
          ]),
        ),
      ),
    ]);
  }
}

class _IdRow extends StatelessWidget {
  const _IdRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13.5, color: _muted))),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: _ink)),
        ]),
      );
}

/* ------------------------------------------------------------------ */
/* Certificates                                                        */
/* ------------------------------------------------------------------ */
class ParentCertificatesPage extends StatelessWidget {
  const ParentCertificatesPage({super.key});

  static const types = {
    'Bonafide Certificate': Icons.verified_rounded,
    'Study Certificate': Icons.school_rounded,
    'Character Certificate': Icons.workspace_premium_rounded,
    'Transfer Certificate (TC)': Icons.swap_horiz_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final store = ParentServicesStore.instance;
    return _Page(title: tr('Certificates'), children: [
      _Hero(
        icon: Icons.workspace_premium_rounded,
        title: tr('Request a certificate'),
        subtitle: tr('Apply online. The school office prepares it and tells you when it is ready to collect.'),
      ),
      const SizedBox(height: 4),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.35,
        padding: const EdgeInsets.only(top: 14),
        children: [
          for (final entry in types.entries)
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _request(context, entry.key),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: _line)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(color: _indigo.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(entry.value, color: _indigo),
                    ),
                    const Spacer(),
                    Text(tr(entry.key), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: _ink)),
                    Text(tr('Tap to request'), style: const TextStyle(fontSize: 12.5, color: _muted)),
                  ]),
                ),
              ),
            ),
        ],
      ),
      _Section(tr('My requests')),
      if (store.certificates.isEmpty) _Card(child: Text(tr('No requests yet.'))),
      for (final c in store.certificates)
        _Card(
          child: Row(children: [
            Icon(Icons.description_rounded, color: _indigo),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr(c.type), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                Text('${c.id} · ${c.purpose} · ${_d(c.requestedOn)}', style: const TextStyle(fontSize: 13, color: _muted)),
              ]),
            ),
            _Pill(tr(c.status), _statusColor(c.status)),
          ]),
        ),
    ]);
  }

  Future<void> _request(BuildContext context, String type) async {
    final purpose = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(sheet).bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(type), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          TextField(
            controller: purpose,
            autofocus: true,
            decoration: InputDecoration(labelText: tr('Purpose'), hintText: tr('e.g. passport, scholarship, bank account')),
          ),
          if (type.startsWith('Transfer'))
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(tr('A TC is issued after fee, library and transport dues are cleared.'),
                  style: const TextStyle(fontSize: 13, color: _amber)),
            ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _indigo, minimumSize: const Size.fromHeight(52)),
            onPressed: () => Navigator.pop(sheet, true),
            child: Text(tr('Send request')),
          ),
        ]),
      ),
    );
    if (ok == true) {
      ParentServicesStore.instance.requestCertificate(type, purpose.text.trim().isEmpty ? 'General' : purpose.text.trim());
      if (context.mounted) _toast(context, tr('Request sent to the school office'));
    }
  }
}

/* ------------------------------------------------------------------ */
/* Library                                                             */
/* ------------------------------------------------------------------ */
class ParentLibraryPage extends StatelessWidget {
  const ParentLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final loans = [
      ('Wings of Fire', 'A. P. J. Abdul Kalam', now.subtract(const Duration(days: 10)), now.add(const Duration(days: 4))),
      ('Malgudi Days', 'R. K. Narayan', now.subtract(const Duration(days: 17)), now.subtract(const Duration(days: 3))),
    ];
    final history = [('The Discovery of India', 'Jawaharlal Nehru'), ('Panchatantra Tales', 'Vishnu Sharma')];
    final fine = loans.where((l) => l.$4.isBefore(now)).fold<int>(0, (sum, l) => sum + now.difference(l.$4).inDays * 2);
    return _Page(title: tr('Library'), children: [
      _Hero(
        icon: Icons.local_library_rounded,
        title: tr('Books with your child'),
        subtitle: tr('Due dates and late fines from the school library.'),
        trailing: fine > 0 ? _Pill('₹$fine ${tr('fine')}', Colors.white) : null,
      ),
      for (final l in loans)
        _Card(
          child: Row(children: [
            Container(
              width: 48,
              height: 64,
              decoration: BoxDecoration(
                gradient: AppLook.gradient(AppLook.gradient(LinearGradient(colors: l.$4.isBefore(now) ? [_red, const Color(0xFFF87171)] : [_indigo, _violet]))),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.menu_book_rounded, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.$1, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                Text(l.$2, style: const TextStyle(fontSize: 13, color: _muted)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    minHeight: 7,
                    value: (now.difference(l.$3).inDays / l.$4.difference(l.$3).inDays).clamp(0, 1).toDouble(),
                    color: l.$4.isBefore(now) ? _red : _indigo,
                    backgroundColor: const Color(0xFFEEF0F6),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.$4.isBefore(now)
                      ? '${tr('Overdue')} · ${now.difference(l.$4).inDays} ${tr('days')} · ₹${now.difference(l.$4).inDays * 2}'
                      : '${tr('Return by')} ${_d(l.$4)}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: l.$4.isBefore(now) ? _red : _muted),
                ),
              ]),
            ),
          ]),
        ),
      _Section(tr('Recently read')),
      _Card(
        child: Column(children: [
          for (final h in history)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_rounded, color: _green),
              title: Text(h.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(h.$2),
            ),
        ]),
      ),
    ]);
  }
}

/* ------------------------------------------------------------------ */
/* Hostel                                                              */
/* ------------------------------------------------------------------ */
class ParentHostelPage extends StatelessWidget {
  const ParentHostelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ParentServicesStore.instance;
    return _Page(
      title: tr('Hostel'),
      action: FloatingActionButton.extended(
        backgroundColor: _indigo,
        foregroundColor: Colors.white,
        onPressed: () => _outpass(context),
        icon: const Icon(Icons.directions_walk_rounded),
        label: Text(tr('Request outpass')),
      ),
      children: [
        _Hero(icon: Icons.bed_rounded, title: tr('Boys Block A · Room A-101'), subtitle: tr('Bed 2 of 4 · Warden: Mr. Suresh Reddy')),
        Row(children: [
          Expanded(child: _MiniStat(Icons.nightlight_round, tr('Last night'), tr('Present'), _green)),
          const SizedBox(width: 10),
          Expanded(child: _MiniStat(Icons.restaurant_rounded, tr('Mess today'), tr('3 meals'), _indigo)),
        ]),
        _Card(
          child: Row(children: [
            CircleAvatar(backgroundColor: Color(0xFFEEF2FF), child: Icon(Icons.person_rounded, color: _indigo)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Mr. Suresh Reddy', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                Text(tr('Hostel warden'), style: const TextStyle(fontSize: 13, color: _muted)),
              ]),
            ),
            IconButton.filledTonal(
              onPressed: () => _toast(context, '+91 98480 22110'),
              icon: const Icon(Icons.call_rounded),
              tooltip: tr('Call'),
            ),
          ]),
        ),
        _Section(tr('Outpass requests')),
        for (final o in store.outpasses)
          _Card(
            child: Row(children: [
              Icon(Icons.exit_to_app_rounded, color: _indigo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.reason, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  Text('${_d(o.from)} → ${_d(o.to)}', style: const TextStyle(fontSize: 13, color: _muted)),
                ]),
              ),
              _Pill(tr(o.status), _statusColor(o.status)),
            ]),
          ),
      ],
    );
  }

  Future<void> _outpass(BuildContext context) async {
    final reason = TextEditingController();
    final now = DateTime.now();
    var range = DateTimeRange(start: now.add(const Duration(days: 1)), end: now.add(const Duration(days: 2)));
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(sheet).bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Request outpass'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () async {
                final picked = await showDateRangePicker(
                    context: sheet, firstDate: now, lastDate: now.add(const Duration(days: 60)), initialDateRange: range);
                if (picked != null) setSheet(() => range = picked);
              },
              icon: const Icon(Icons.date_range_rounded),
              label: Text('${_d(range.start)} → ${_d(range.end)}'),
            ),
            const SizedBox(height: 12),
            TextField(controller: reason, decoration: InputDecoration(labelText: tr('Reason'))),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _indigo, minimumSize: const Size.fromHeight(52)),
              onPressed: () => Navigator.pop(sheet, true),
              child: Text(tr('Send to warden')),
            ),
          ]),
        ),
      ),
    );
    if (ok == true) {
      ParentServicesStore.instance.requestOutpass(range.start, range.end, reason.text.trim().isEmpty ? 'Home visit' : reason.text.trim());
      if (context.mounted) _toast(context, tr('Outpass request sent to the warden'));
    }
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.icon, this.label, this.value, this.color);
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => _Card(
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 12.5, color: _muted)),
              Text(value, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: color)),
            ]),
          ),
        ]),
      );
}

/* ------------------------------------------------------------------ */
/* Events & gallery                                                    */
/* ------------------------------------------------------------------ */
class ParentGalleryPage extends StatelessWidget {
  const ParentGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = [
      ('Annual Day 2026', now.add(const Duration(days: 12)), 'School auditorium · 5:00 PM'),
      ('Science Exhibition', now.add(const Duration(days: 26)), 'Main block labs · 10:00 AM'),
    ];
    final albums = [
      ('Independence Day', 24, [const Color(0xFFF97316), const Color(0xFF16A34A)], Icons.flag_rounded),
      ('Sports Day', 41, [_indigo, const Color(0xFF06B6D4)], Icons.emoji_events_rounded),
      ('Diwali celebration', 18, [const Color(0xFFF59E0B), const Color(0xFFDB2777)], Icons.celebration_rounded),
      ('Field trip · Birla Science Centre', 32, [const Color(0xFF0EA5E9), _violet], Icons.science_rounded),
    ];
    return _Page(title: tr('Events & gallery'), children: [
      _Section(tr('Upcoming events')),
      for (final e in upcoming)
        _Card(
          child: Row(children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: _indigo.withValues(alpha: .09), borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                Text('${e.$2.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _indigo)),
                Text(DateFormat('MMM').format(e.$2).toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _indigo)),
              ]),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.$1, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                Text(e.$3, style: const TextStyle(fontSize: 13, color: _muted)),
              ]),
            ),
            _Pill('${e.$2.difference(now).inDays} ${tr('days')}', _indigo),
          ]),
        ),
      _Section(tr('Photo albums')),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        padding: const EdgeInsets.only(top: 12),
        children: [
          for (final a in albums)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: AppLook.gradient(AppLook.gradient(LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: a.$3))),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(a.$4, color: Colors.white, size: 30),
                const Spacer(),
                Text(a.$1, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                Text('${a.$2} ${tr('photos')}', style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 12.5)),
              ]),
            ),
        ],
      ),
    ]);
  }
}

/* ------------------------------------------------------------------ */
/* Surveys                                                             */
/* ------------------------------------------------------------------ */
class ParentSurveysPage extends StatelessWidget {
  const ParentSurveysPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ParentServicesStore.instance;
    final open = store.surveys.where((s) => !s.done).toList();
    final done = store.surveys.where((s) => s.done).toList();
    return _Page(title: tr('Surveys & feedback'), children: [
      _Hero(icon: Icons.rate_review_rounded, title: tr('Your opinion matters'), subtitle: tr('Short surveys from the school. Takes less than a minute.')),
      if (open.isEmpty) _Card(child: Text(tr('All surveys completed — thank you!'))),
      for (final s in open)
        _Card(
          child: Row(children: [
            Icon(Icons.poll_rounded, color: _indigo),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                Text('${s.questions.length} ${tr('questions')}', style: const TextStyle(fontSize: 13, color: _muted)),
              ]),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _indigo),
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _SurveyForm(survey: s))),
              child: Text(tr('Start')),
            ),
          ]),
        ),
      if (done.isNotEmpty) _Section(tr('Completed')),
      for (final s in done)
        _Card(child: Row(children: [
          const Icon(Icons.check_circle_rounded, color: _green),
          const SizedBox(width: 12),
          Expanded(child: Text(s.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
        ])),
    ]);
  }
}

class _SurveyForm extends StatefulWidget {
  const _SurveyForm({required this.survey});
  final Survey survey;

  @override
  State<_SurveyForm> createState() => _SurveyFormState();
}

class _SurveyFormState extends State<_SurveyForm> {
  late final ratings = List<int>.filled(widget.survey.questions.length, 0);
  final comment = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final complete = ratings.every((r) => r > 0);
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(title: Text(widget.survey.title)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 30), children: [
        for (var i = 0; i < widget.survey.questions.length; i++)
          _Card(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${i + 1}. ${widget.survey.questions[i]}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.35)),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    iconSize: 34,
                    tooltip: '$star / 5',
                    onPressed: () => setState(() => ratings[i] = star),
                    icon: Icon(star <= ratings[i] ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: star <= ratings[i] ? _amber : const Color(0xFFCBD5E1)),
                  ),
              ]),
            ]),
          ),
        _Card(child: TextField(controller: comment, maxLines: 3, decoration: InputDecoration(labelText: tr('Anything else? (optional)')))),
        const SizedBox(height: 18),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _indigo, minimumSize: const Size.fromHeight(54)),
          onPressed: complete
              ? () {
                  ParentServicesStore.instance.completeSurvey(widget.survey);
                  Navigator.pop(context);
                  _toast(context, tr('Thank you for your feedback'));
                }
              : null,
          child: Text(tr('Submit feedback')),
        ),
      ]),
    );
  }
}
