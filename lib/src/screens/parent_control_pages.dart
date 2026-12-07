import 'package:flutter/material.dart';
import '../school_brand.dart';
import '../look.dart';
import '../l10n/strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../state/parent_bloc.dart';
import '../theme.dart';
import 'connected_workflows.dart';

class ParentActionCenterPage extends StatelessWidget {
  const ParentActionCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ready = context.watch<ParentBloc>().state as ParentReady;
    final now = DateTime.now();
    final actions = <_ParentAction>[
      ...ready.data.fees.where((fee) => fee.balance > 0).map((fee) => _ParentAction(
          Icons.payments_rounded,
          fee.title,
          '₹${fee.balance.toStringAsFixed(0)} due · ${DateFormat('dd MMM').format(fee.dueDate)}',
          fee.dueDate.isBefore(now) ? 'Overdue' : 'Fee',
          orisonRed)),
      ...ready.data.homework.where((item) => !item.completed).map((item) =>
          _ParentAction(
              Icons.edit_note_rounded,
              item.title,
              '${item.subject} · Due ${DateFormat('dd MMM').format(item.dueDate)}',
              'Homework',
              SchoolBrand.primary)),
      ...ready.data.notices.where((item) => item.unread).take(3).map((item) =>
          _ParentAction(
              Icons.notifications_active_rounded,
              item.title,
              'Issued by ${item.issuer}',
              'Unread notice',
              const Color(0xFFDB2777))),
      ...ready.data.helpRequests.where((item) => item.status != 'Resolved').map(
          (item) => _ParentAction(
              Icons.support_agent_rounded,
              '${item.category} request',
              item.status,
              'Support',
              const Color(0xFF475569))),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr('Action required'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ControlHero(
              icon: Icons.task_alt_rounded,
              eyebrow: 'PARENT CONTROL CENTRE',
              title: '${actions.length} items need attention',
              subtitle:
                  '${ready.student.name} · Fees, learning, notices and requests'),
          const SizedBox(height: 16),
          if (actions.isEmpty)
            const _EmptyControl(
                title: 'You are all caught up',
                detail: 'There are no pending parent actions.'),
          ...actions.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                      backgroundColor: item.color.withValues(alpha: .1),
                      child: Icon(item.icon, color: item.color)),
                  title: Text(item.title,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  subtitle:
                      Text(item.detail, style: const TextStyle(fontSize: 11.5)),
                  trailing: Chip(
                      label: Text(item.type,
                          style: const TextStyle(fontSize: 11))),
                ),
              )),
        ],
      ),
    );
  }
}

class ParentSchoolCalendarPage extends StatefulWidget {
  const ParentSchoolCalendarPage({super.key});
  @override
  State<ParentSchoolCalendarPage> createState() =>
      _ParentSchoolCalendarPageState();
}

class _ParentSchoolCalendarPageState extends State<ParentSchoolCalendarPage> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  @override
  Widget build(BuildContext context) {
    final ready = context.watch<ParentBloc>().state as ParentReady;
    final events = ready.data.calendarItems
        .where((event) =>
            event.date.year == month.year && event.date.month == month.month)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('School calendar'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _ControlHero(
            icon: Icons.calendar_month_rounded,
            eyebrow: 'SCHOOL CALENDAR',
            title: DateFormat('MMMM yyyy').format(month),
            subtitle: 'Exams, fees, events, holidays and parent meetings'),
        const SizedBox(height: 12),
        Row(children: [
          IconButton(
              onPressed: () =>
                  setState(() => month = DateTime(month.year, month.month - 1)),
              icon: const Icon(Icons.chevron_left_rounded)),
          Expanded(
              child: Text(DateFormat('MMMM yyyy').format(month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w900))),
          IconButton(
              onPressed: () =>
                  setState(() => month = DateTime(month.year, month.month + 1)),
              icon: const Icon(Icons.chevron_right_rounded)),
        ]),
        if (events.isEmpty)
          const _EmptyControl(
              title: 'No scheduled items',
              detail: 'The school has not published events for this month.'),
        ...events.map((event) => Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: ListTile(
              leading: Container(
                  width: 48,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                      color: _calendarColor(event.type).withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text(DateFormat('dd\nMMM').format(event.date),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: _calendarColor(event.type),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900))),
              title: Text(event.title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800)),
              subtitle: Text('${event.type} · Published by ${event.ownerRole}',
                  style: const TextStyle(fontSize: 11.5)),
              trailing: Text(DateFormat('dd MMM').format(event.updatedAt),
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ))),
      ]),
    );
  }
}

class ParentConsentSafetyPage extends StatefulWidget {
  const ParentConsentSafetyPage({super.key});
  @override
  State<ParentConsentSafetyPage> createState() =>
      _ParentConsentSafetyPageState();
}

class _ParentConsentSafetyPageState extends State<ParentConsentSafetyPage> {
  @override
  Widget build(BuildContext context) {
    final ready = context.watch<ParentBloc>().state as ParentReady;
    final student = ready.student;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Consent & safety'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _ControlHero(
            icon: Icons.health_and_safety_rounded,
            eyebrow: 'FAMILY SAFETY',
            title: student.name,
            subtitle: 'Consent, emergency information and authorized pickup'),
        const SizedBox(height: 16),
        const _SectionTitle('Authorized pickup people'),
        ...ready.data.pickupPeople.map((person) => _IdentityCard(
            name: person.name,
            relation:
                '${person.relation} · Valid to ${DateFormat('dd MMM yyyy').format(person.validUntil)}',
            status: person.status)),
        OutlinedButton.icon(
            onPressed: () => _addPickupPerson(context),
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('Add temporary pickup person')),
        const SizedBox(height: 20),
        const _SectionTitle('Pending consent requests'),
        ...ready.data.consents.map((consent) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(consent.title,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(
                          '${consent.detail}\nRequested by ${consent.ownerRole}',
                          style: const TextStyle(fontSize: 11.5, height: 1.4)),
                      const SizedBox(height: 10),
                      if (consent.decision != 'Pending')
                        Text(
                            consent.decision == 'Granted'
                                ? 'Consent granted · Recorded with parent identity'
                                : 'Consent declined · School notified',
                            style: TextStyle(
                                color: consent.decision == 'Granted'
                                    ? const Color(0xFF07966C)
                                    : orisonRed,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800))
                      else
                        Row(children: [
                          Expanded(
                              child: OutlinedButton(
                                  onPressed: () => setState(() => context
                                      .read<ParentBloc>()
                                      .add(ParentConsentDecided(
                                          consent.id, 'Declined'))),
                                  child: const Text('Decline'))),
                          const SizedBox(width: 8),
                          Expanded(
                              child: FilledButton(
                                  onPressed: () => setState(() => context
                                      .read<ParentBloc>()
                                      .add(ParentConsentDecided(
                                          consent.id, 'Granted'))),
                                  child: const Text('Give consent'))),
                        ]),
                    ])))),
        const SizedBox(height: 10),
        const _SectionTitle('Emergency information'),
        Card(
            child: ListTile(
                leading:
                    Icon(Icons.medical_information_rounded, color: orisonRed),
                title: Text('Medical conditions & allergies',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                subtitle: Text(
                    'No medical alerts recorded · Last verified by Parent',
                    style: TextStyle(fontSize: 11.5)),
                trailing: Icon(Icons.chevron_right_rounded))),
      ]),
    );
  }
}

class ParentCommunicationPage extends StatelessWidget {
  const ParentCommunicationPage({super.key});
  @override
  Widget build(BuildContext context) {
    final ready = context.watch<ParentBloc>().state as ParentReady;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Contact school'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const _ControlHero(
            icon: Icons.forum_rounded,
            eyebrow: 'CONTROLLED COMMUNICATION',
            title: 'Contact the right team',
            subtitle:
                'Messages stay inside the school system; personal staff numbers remain private.'),
        const SizedBox(height: 16),
        ...const [
          (
            'Class teacher',
            'Academic questions · Replies within 1 school day',
            Icons.school_rounded
          ),
          (
            'Accounts office',
            'Fees, receipts and payment correction · 4 working hours',
            Icons.account_balance_wallet_rounded
          ),
          (
            'Transport desk',
            'Route, pickup and live-bus support · 30 minutes',
            Icons.directions_bus_rounded
          ),
          (
            'Parent relations',
            'Complaints and service escalation · 3 working hours',
            Icons.support_agent_rounded
          ),
        ].map((item) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
                leading: Icon(item.$3, color: const Color(0xFF3157C8)),
                title: Text(item.$1,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800)),
                subtitle: Text(item.$2, style: const TextStyle(fontSize: 11.5)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _composeMessage(context, item.$1)))),
        ParentConversationList(
            parentName: ready.data.profile.name,
            refreshKey: ready.data.conversations.length),
      ]),
    );
  }
}

Future<void> _composeMessage(BuildContext context, String department) async {
  final subject = TextEditingController();
  final message = TextEditingController();
  final send = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Message $department'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
            controller: subject,
            decoration: const InputDecoration(labelText: 'Subject')),
        const SizedBox(height: 10),
        TextField(
            controller: message,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Message')),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('Cancel'))),
        FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Send securely')),
      ],
    ),
  );
  if (send == true &&
      subject.text.trim().isNotEmpty &&
      message.text.trim().isNotEmpty &&
      context.mounted) {
    context.read<ParentBloc>().add(ParentMessageSent(
        department: department,
        subject: subject.text.trim(),
        message: message.text.trim()));
  }
}

Future<void> _addPickupPerson(BuildContext context) async {
  final name = TextEditingController();
  final relation = TextEditingController();
  final add = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Temporary pickup person'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Full name')),
        const SizedBox(height: 10),
        TextField(
            controller: relation,
            decoration: const InputDecoration(labelText: 'Relationship')),
        const SizedBox(height: 10),
        const Text(
            'Authorization will remain valid for one day and requires school verification.',
            style: TextStyle(fontSize: 12)),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('Cancel'))),
        FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('Submit'))),
      ],
    ),
  );
  if (add == true &&
      name.text.trim().isNotEmpty &&
      relation.text.trim().isNotEmpty &&
      context.mounted) {
    context.read<ParentBloc>().add(AuthorizedPickupAdded(
        name: name.text.trim(),
        relation: relation.text.trim(),
        validUntil: DateTime.now().add(const Duration(days: 1))));
  }
}

Color _calendarColor(String type) => switch (type) {
      'Fee deadline' => orisonRed,
      'Exam' => const Color(0xFFE56B38),
      'PTM' => const Color(0xFF3157C8),
      _ => const Color(0xFF07966C),
    };

class _ControlHero extends StatelessWidget {
  const _ControlHero(
      {required this.icon,
      required this.eyebrow,
      required this.title,
      required this.subtitle});
  final IconData icon;
  final String eyebrow;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          gradient: AppLook.gradient(AppLook.gradient(LinearGradient(
              colors: [Color(0xFF17233C), Color(0xFF315B86)]))),
          borderRadius: BorderRadius.circular(23)),
      child: Row(children: [
        CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white12,
            child: Icon(icon, color: Colors.white)),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(eyebrow,
              style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(subtitle,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 11.5, height: 1.35))
        ]))
      ]));
}

class _EmptyControl extends StatelessWidget {
  const _EmptyControl({required this.title, required this.detail});
  final String title;
  final String detail;
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          leading: const Icon(Icons.task_alt_rounded, color: Color(0xFF07966C)),
          title: Text(title),
          subtitle: Text(detail)));
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)));
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard(
      {required this.name, required this.relation, required this.status});
  final String name;
  final String relation;
  final String status;
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person_rounded)),
          title: Text(name,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          subtitle: Text(relation, style: const TextStyle(fontSize: 11.5)),
          trailing: Text(status,
              style: const TextStyle(
                  color: Color(0xFF07966C),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800))));
}

class _ParentAction {
  const _ParentAction(
      this.icon, this.title, this.detail, this.type, this.color);
  final IconData icon;
  final String title;
  final String detail;
  final String type;
  final Color color;
}
