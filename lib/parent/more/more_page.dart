import 'package:orison_parent_app/parent/more/widgets/more_shimmer.dart';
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

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ready = context.watch<ParentBloc>().state as ParentReady;
    final pendingHomework =
        ready.data.homework.where((item) => !item.completed).length;
    final unread = ready.data.notices.where((item) => item.unread).length;
    final learning = <_MoreService>[
      const _MoreService(
          Icons.school_rounded,
          'Academics',
          'Performance & insights',
          Color(0xFF3157C8),
          _MoreModulePage(title: 'Academics', child: AcademicsPage())),
      const _MoreService(Icons.fact_check_rounded, 'Attendance',
          'Calendar & trends', Color(0xFF07966C), AttendancePage()),
      const _MoreService(Icons.edit_note_rounded, 'Homework',
          'Track work status', Color(0xFF5B52D9), HomeworkPage()),
      const _MoreService(Icons.calendar_month_rounded, 'Timetable',
          'Daily class plan', Color(0xFFDB2777), TimetablePage()),
      const _MoreService(Icons.assignment_rounded, 'Exams',
          'Schedule & results', Color(0xFFE56B38), ExamsPage()),
      const _MoreService(Icons.compare_arrows_rounded, 'Compare exams',
          'Progress comparison', Color(0xFF7C3AED), ExamComparisonPage()),
    ];
    final services = <_MoreService>[
      const _MoreService(Icons.badge_rounded, 'Hall tickets',
          'Current & previous', Color(0xFF0891B2), HallTicketsPage()),
      const _MoreService(
          Icons.account_balance_wallet_rounded,
          'Fees',
          'Payments & receipts',
          Color(0xFFC4141B),
          _MoreModulePage(title: 'Fees', child: FeesPage())),
      const _MoreService(Icons.medical_information_rounded, 'Apply leave',
          'Requests & status', Color(0xFF0D9488), LeavePage()),
      const _MoreService(Icons.directions_bus_filled_rounded, 'Transport',
          'Live bus & route', Color(0xFFF59E0B), TransportPage()),
      const _MoreService(Icons.notifications_active_rounded, 'Notices',
          'School announcements', Color(0xFFDC4764), NotificationsPage()),
      const _MoreService(Icons.support_agent_rounded, 'Help desk',
          'School & app support', Color(0xFF475569), HelpDeskPage()),
      const _MoreService(Icons.person_rounded, 'Parent profile',
          'Contact & children', Color(0xFF8A43C6), ProfilePage()),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 34),
      children: [
        _MoreHero(
          studentName: ready.student.name,
          serviceCount: learning.length + services.length,
          pendingHomework: pendingHomework,
          unreadNotices: unread,
        ),
        const SizedBox(height: 23),
        const _MoreSectionHeader(
          title: 'Learning & progress',
          subtitle: 'Everything related to your child’s academics',
        ),
        const SizedBox(height: 11),
        _MoreServicesGrid(items: learning),
        const SizedBox(height: 23),
        const _MoreSectionHeader(
          title: 'Parent services',
          subtitle: 'Requests, payments, travel and communication',
        ),
        const SizedBox(height: 11),
        _MoreServicesGrid(items: services),
        const SizedBox(height: 18),
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
          borderRadius: BorderRadius.circular(19),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF20232B),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: Colors.white12,
                child: Icon(Icons.settings_rounded, color: Colors.white),
              ),
              SizedBox(width: 11),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('App & account settings',
                          style: TextStyleHelper.instance.body13ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
                      SizedBox(height: 2),
                      Text('Preferences, privacy, support and logout',
                          style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Colors.white54)),
                    ]),
              ),
              Icon(Icons.arrow_forward_rounded,
                  color: Colors.white70, size: 19),
            ]),
          ),
        ),
      ],
    );
  }
}

class _MoreService {
  const _MoreService(
      this.icon, this.title, this.subtitle, this.color, this.page);

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget page;
}

class _MoreModulePage extends StatelessWidget {
  const _MoreModulePage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: child,
      );
}

class _MoreHero extends StatelessWidget {
  const _MoreHero({
    required this.studentName,
    required this.serviceCount,
    required this.pendingHomework,
    required this.unreadNotices,
  });

  final String studentName;
  final int serviceCount;
  final int pendingHomework;
  final int unreadNotices;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1C1B28), Color(0xFF3A294E), Color(0xFF7D2944)],
          ),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF512C48).withValues(alpha: .22),
              blurRadius: 23,
              offset: const Offset(0, 11),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(15),
              ),
              child:
                  const Icon(Icons.apps_rounded, color: Colors.white, size: 25),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PARENT SERVICE CENTER',
                        style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Colors.white54, letterSpacing: 1)),
                    const SizedBox(height: 3),
                    Text('$studentName’s school life',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: Colors.white)),
                  ]),
            ),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            _MoreHeroMetric(value: '$serviceCount', label: 'Services'),
            const SizedBox(width: 8),
            _MoreHeroMetric(value: '$pendingHomework', label: 'Homework due'),
            const SizedBox(width: 8),
            _MoreHeroMetric(value: '$unreadNotices', label: 'New notices'),
          ]),
        ]),
      );
}

class _MoreHeroMetric extends StatelessWidget {
  const _MoreHeroMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(14),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: TextStyleHelper.instance.title17BlackPlusJakartaSans.copyWith(color: Colors.white)),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyleHelper.instance.body8RegularPlusJakartaSans.copyWith(color: Colors.white54)),
          ]),
        ),
      );
}

class _MoreSectionHeader extends StatelessWidget {
  const _MoreSectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  TextStyleHelper.instance.title18BlackPlusJakartaSans),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
        ],
      );
}

class _MoreServicesGrid extends StatelessWidget {
  const _MoreServicesGrid({required this.items});

  final List<_MoreService> items;

  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.72,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => item.page),
            ),
            borderRadius: BorderRadius.circular(19),
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: const Color(0xFFE4E6EA)),
                boxShadow: [
                  BoxShadow(
                    color: item.color.withValues(alpha: .035),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(item.icon, color: item.color, size: 22),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyleHelper.instance.body11BlackPlusJakartaSans),
                      const SizedBox(height: 3),
                      Text(item.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyleHelper.instance.body8RegularPlusJakartaSans.copyWith(color: Color(0xFF7B8796), height: 1.25)),
                    ],
                  ),
                ),
              ]),
            ),
          );
        },
      );
}

