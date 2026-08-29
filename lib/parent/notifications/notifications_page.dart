import 'package:orison_parent_app/parent/notifications/widgets/notifications_shimmer.dart';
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

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const _filters = [
    'All',
    'Unread',
    'Academics',
    'Fees',
    'Events',
    'Transport',
  ];
  String _filter = 'All';

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7F7F9),
        appBar: AppBar(title: Text('School notices')),
        body: BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {
          final ready = state as ParentReady;
          final notices = ready.data.notices;
          final unread = notices.where((notice) => notice.unread).length;
          final urgent =
              notices.where((notice) => notice.priority == 'Urgent').length;
          final visible = notices.where((notice) {
            if (_filter == 'All') return true;
            if (_filter == 'Unread') return notice.unread;
            return notice.category == _filter;
          }).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _NoticeCenterHero(
                total: notices.length,
                unread: unread,
                urgent: urgent,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final selected = filter == _filter;
                    final count = filter == 'All'
                        ? notices.length
                        : filter == 'Unread'
                            ? unread
                            : notices
                                .where((notice) => notice.category == filter)
                                .length;
                    return ChoiceChip(
                      selected: selected,
                      label: Text('$filter  $count'),
                      onSelected: (_) => setState(() => _filter = filter),
                      selectedColor: const Color(0xFF29233F),
                      labelStyle: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color:
                            selected ? Colors.white : const Color(0xFF64748B)),
                      side: BorderSide(
                        color: selected
                            ? const Color(0xFF29233F)
                            : const Color(0xFFDDE0E4),
                      ),
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: Text(
                    _filter == 'All' ? 'Latest notices' : '$_filter notices',
                    style: TextStyleHelper.instance.title18BlackPlusJakartaSans,
                  ),
                ),
                Text('${visible.length} notices',
                    style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              ]),
              const SizedBox(height: 11),
              if (visible.isEmpty)
                const _NoticeEmptyState()
              else
                ...visible.map((notice) => _NoticeCard(
                      notice: notice,
                      onTap: () {
                        if (notice.unread) {
                          context
                              .read<ParentBloc>()
                              .add(NoticeOpened(notice.id));
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NoticeDetailPage(notice: notice),
                          ),
                        );
                      },
                    )),
            ],
          );
        }),
      );
}

(Color, IconData) noticeCategoryStyle(String category) => switch (category) {
      'Academics' => (const Color(0xFF3157C8), Icons.school_rounded),
      'Fees' => (const Color(0xFFD14A45), Icons.account_balance_wallet_rounded),
      'Events' => (const Color(0xFF8A43C6), Icons.event_available_rounded),
      'Transport' => (
          const Color(0xFF07966C),
          Icons.directions_bus_filled_rounded
        ),
      _ => (const Color(0xFF64748B), Icons.campaign_rounded),
    };

String noticeTimeLabel(DateTime time) {
  final now = DateTime.now();
  final today = DateUtils.dateOnly(now);
  final date = DateUtils.dateOnly(time);
  final days = today.difference(date).inDays;
  if (days == 0) return 'Today · ${DateFormat('h:mm a').format(time)}';
  if (days == 1) return 'Yesterday · ${DateFormat('h:mm a').format(time)}';
  return DateFormat('dd MMM yyyy').format(time);
}

class _NoticeCenterHero extends StatelessWidget {
  const _NoticeCenterHero({
    required this.total,
    required this.unread,
    required this.urgent,
  });
  final int total;
  final int unread;
  final int urgent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF261B35), Color(0xFF642652), Color(0xFFC53246)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6A294F).withValues(alpha: .23),
              blurRadius: 24,
              offset: const Offset(0, 11),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: Colors.white12,
              child: Icon(Icons.notifications_active_rounded,
                  color: Colors.white, size: 28),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PARENT NOTICE CENTER',
                        style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1)),
                    SizedBox(height: 4),
                    Text('Stay informed',
                        style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: Colors.white)),
                    Text('Official updates from Orison School',
                        style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white70)),
                  ]),
            ),
          ]),
          const SizedBox(height: 19),
          Row(children: [
            Expanded(
              child: _NoticeHeroMetric(
                  value: '$total',
                  label: 'All notices',
                  icon: Icons.inbox_rounded),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _NoticeHeroMetric(
                  value: '$unread',
                  label: 'Unread',
                  icon: Icons.mark_email_unread_rounded,
                  accent: const Color(0xFFFFD166)),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _NoticeHeroMetric(
                  value: '$urgent',
                  label: 'Urgent',
                  icon: Icons.priority_high_rounded,
                  accent: const Color(0xFFFF9B94)),
            ),
          ]),
        ]),
      );
}

class _NoticeHeroMetric extends StatelessWidget {
  const _NoticeHeroMetric({
    required this.value,
    required this.label,
    required this.icon,
    this.accent = const Color(0xFFD8CAFF),
  });
  final String value;
  final String label;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Icon(icon, color: accent, size: 17),
          const SizedBox(width: 7),
          Text(value,
              style: TextStyleHelper.instance.title17BlackPlusJakartaSans.copyWith(color: Colors.white)),
          const SizedBox(width: 4),
          Expanded(
            child: Text(label,
                maxLines: 2,
                style: TextStyleHelper.instance.body8RegularPlusJakartaSans.copyWith(color: Colors.white60)),
          ),
        ]),
      );
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice, required this.onTap});
  final Notice notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = noticeCategoryStyle(notice.category);
    final urgent = notice.priority == 'Urgent';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: urgent
              ? const Color(0xFFF0B7B2)
              : notice.unread
                  ? color.withValues(alpha: .3)
                  : const Color(0xFFE4E5E9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .028),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 23),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: .09),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(notice.category.toUpperCase(),
                              style: TextStyleHelper.instance.body7BlackPlusJakartaSans.copyWith(color: color, letterSpacing: .5)),
                        ),
                        if (urgent) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFECEA),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text('URGENT',
                                style: TextStyleHelper.instance.body7BlackPlusJakartaSans.copyWith(color: Color(0xFFD14A45))),
                          ),
                        ],
                        const Spacer(),
                        if (notice.unread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: color, shape: BoxShape.circle),
                          ),
                      ]),
                      const SizedBox(height: 7),
                      Text(notice.title,
                          style: TextStyleHelper.instance.body14RegularPlusJakartaSans.copyWith(height: 1.3, fontWeight: notice.unread
                                  ? FontWeight.w900
                                  : FontWeight.w800)),
                    ]),
              ),
            ]),
            const SizedBox(height: 11),
            Text(notice.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF5F6C7B), height: 1.45)),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.account_balance_outlined,
                  color: Color(0xFF94A3B8), size: 14),
              const SizedBox(width: 4),
              Expanded(
                child: Text(notice.issuer,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              ),
              if (notice.attachmentName != null) ...[
                const Icon(Icons.attachment_rounded,
                    color: Color(0xFF64748B), size: 14),
                const SizedBox(width: 8),
              ],
              Text(noticeTimeLabel(notice.time),
                  style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8), size: 17),
            ]),
          ]),
        ),
      ),
    );
  }
}

class NoticeDetailPage extends StatelessWidget {
  const NoticeDetailPage({required this.notice});
  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = noticeCategoryStyle(notice.category);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F9),
      appBar: AppBar(title: Text('Notice details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: .95),
                  color.withValues(alpha: .7)
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: .2),
                  blurRadius: 20,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white12,
                  child: Icon(icon, color: Colors.white, size: 25),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(notice.priority.toUpperCase(),
                      style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Colors.white)),
                ),
              ]),
              const SizedBox(height: 17),
              Text(notice.category.toUpperCase(),
                  style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: .9)),
              const SizedBox(height: 5),
              Text(notice.title,
                  style: TextStyleHelper.instance.title21BlackPlusJakartaSans.copyWith(color: Colors.white, height: 1.25)),
            ]),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE4E5E9)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFFF0F1F4),
                  child: Icon(Icons.account_balance_rounded,
                      color: Color(0xFF64748B), size: 18),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notice.issuer,
                            style: TextStyleHelper.instance.body12BlackPlusJakartaSans),
                        Text(noticeTimeLabel(notice.time),
                            style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                      ]),
                ),
                Row(children: [
                  Icon(Icons.done_all_rounded,
                      color: Color(0xFF07966C), size: 16),
                  SizedBox(width: 4),
                  Text('Read',
                      style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF07966C))),
                ]),
              ]),
              const SizedBox(height: 17),
              const Divider(height: 1),
              const SizedBox(height: 17),
              Text(notice.body,
                  style: TextStyleHelper.instance.body13RegularPlusJakartaSans.copyWith(color: Color(0xFF334155), height: 1.65)),
              if (notice.attachmentName != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withValues(alpha: .16)),
                  ),
                  child: Row(children: [
                    Icon(Icons.picture_as_pdf_rounded, color: color, size: 27),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Attached document',
                                style: TextStyleHelper.instance.body10BlackPlusJakartaSans),
                            Text(notice.attachmentName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                          ]),
                    ),
                    IconButton(
                      tooltip: 'Download attachment',
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Attachment will download from the school server.')),
                      ),
                      icon: Icon(Icons.download_rounded, color: color),
                    ),
                  ]),
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}

class _NoticeEmptyState extends StatelessWidget {
  const _NoticeEmptyState();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFE4E5E9)),
        ),
        child: Column(children: [
          Icon(Icons.notifications_off_outlined,
              color: Color(0xFF94A3B8), size: 38),
          SizedBox(height: 10),
          Text('No notices in this section',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ]),
      );
}

