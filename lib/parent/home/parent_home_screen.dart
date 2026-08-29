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

typedef ParentHomeScreen = DashboardPage;
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.data});
  final ParentReady data;
  @override
  Widget build(BuildContext context) {
    final student = data.student;
    return ListView(padding: const EdgeInsets.all(16), children: [
      _ParentGreeting(profile: data.data.profile),
      const SizedBox(height: 16),
      _PremiumStudentCard(data: data, student: student),
      const SizedBox(height: 24),
      const _Heading('Quick access'),
      const SizedBox(height: 12),
      const _ParentServicesGrid(),
      const SizedBox(height: 22),
      const _Heading('Today at school'),
      const SizedBox(height: 10),
      _PremiumTodayCard(
        pendingHomework:
            data.data.homework.where((item) => !item.completed).length,
      ),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: _Heading('Latest notice')),
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsPage()),
          ),
          child: Text('View all'),
        ),
      ]),
      const SizedBox(height: 6),
      _LatestNoticeSpotlight(notice: data.data.notices.first),
    ]);
  }
}

class _PremiumTodayCard extends StatelessWidget {
  const _PremiumTodayCard({required this.pendingHomework});

  final int pendingHomework;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF111827), Color(0xFF203E67), Color(0xFF176B75)],
          ),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF203E67).withValues(alpha: .22),
              blurRadius: 23,
              offset: const Offset(0, 11),
            ),
          ],
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 18, 19, 15),
            child: Column(children: [
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF68E0C1).withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(children: [
                    Icon(Icons.bolt_rounded,
                        color: Color(0xFF8AF1D6), size: 13),
                    SizedBox(width: 4),
                    Text('NEXT PERIOD',
                        style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Color(0xFF9AF3DC), letterSpacing: .7)),
                  ]),
                ),
                const Spacer(),
                Text(DateFormat('EEE, dd MMM').format(DateTime.now()),
                    style:
                        TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white60)),
              ]),
              const SizedBox(height: 17),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 53,
                  height: 53,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Icon(Icons.calculate_rounded,
                      color: Colors.white, size: 27),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mathematics',
                          style: TextStyleHelper.instance.title21BlackPlusJakartaSans.copyWith(color: Colors.white, letterSpacing: -.3)),
                      SizedBox(height: 4),
                      Text('Mrs. R. Rao  ·  Period 3',
                          style:
                              TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white60)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Column(children: [
                    Text('10:30',
                        style: TextStyleHelper.instance.body14BlackPlusJakartaSans.copyWith(color: Colors.white)),
                    Text('AM',
                        style: TextStyleHelper.instance.body8RegularPlusJakartaSans.copyWith(color: Colors.white54)),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: _TodayMeta(
                    icon: Icons.schedule_rounded,
                    label: '10:30 – 11:15 AM',
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _TodayMeta(
                    icon: Icons.location_on_outlined,
                    label: 'Room 204',
                  ),
                ),
              ]),
            ]),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .075),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(27),
              ),
            ),
            child: Row(children: [
              const Icon(Icons.assignment_turned_in_outlined,
                  color: Color(0xFFFFD27A), size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$pendingHomework homework ${pendingHomework == 1 ? 'task' : 'tasks'} pending today',
                  style: TextStyleHelper.instance.body10BoldPlusJakartaSans.copyWith(color: Colors.white70),
                ),
              ),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TimetablePage()),
                ),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                iconAlignment: IconAlignment.end,
                label: Text('Full day',
                    style:
                        TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans),
              ),
            ]),
          ),
        ]),
      );
}

class _TodayMeta extends StatelessWidget {
  const _TodayMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .11),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(icon, color: const Color(0xFFB8D9ED), size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Colors.white70)),
          ),
        ]),
      );
}

class _LatestNoticeSpotlight extends StatelessWidget {
  const _LatestNoticeSpotlight({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = noticeCategoryStyle(notice.category);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: notice.unread
              ? color.withValues(alpha: .3)
              : const Color(0xFFE3E5E8),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: () {
          if (notice.unread) {
            context.read<ParentBloc>().add(NoticeOpened(notice.id));
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NoticeDetailPage(notice: notice),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(17),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(notice.category.toUpperCase(),
                            style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: color, letterSpacing: .7)),
                        if (notice.priority == 'Urgent') ...[
                          const SizedBox(width: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFECEA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('URGENT',
                                style: TextStyleHelper.instance.body7BlackPlusJakartaSans.copyWith(color: Color(0xFFD14A45))),
                          ),
                        ],
                      ]),
                      const SizedBox(height: 4),
                      Text(noticeTimeLabel(notice.time),
                          style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8))),
                    ]),
              ),
              if (notice.unread)
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: color.withValues(alpha: .35), blurRadius: 6),
                    ],
                  ),
                ),
            ]),
            const SizedBox(height: 13),
            Text(notice.title,
                style: TextStyleHelper.instance.body15BlackPlusJakartaSans.copyWith(color: Color(0xFF20242C), height: 1.25)),
            const SizedBox(height: 7),
            Text(notice.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.45)),
            const SizedBox(height: 13),
            Row(children: [
              const Icon(Icons.account_balance_outlined,
                  color: Color(0xFF94A3B8), size: 14),
              const SizedBox(width: 5),
              Expanded(
                child: Text(notice.issuer,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              ),
              if (notice.attachmentName != null) ...[
                const Icon(Icons.attach_file_rounded,
                    color: Color(0xFF64748B), size: 14),
                const SizedBox(width: 8),
              ],
              Text('Read notice',
                  style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: color)),
              const SizedBox(width: 3),
              Icon(Icons.arrow_forward_rounded, color: color, size: 15),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _ParentServicesGrid extends StatelessWidget {
  const _ParentServicesGrid();

  @override
  Widget build(BuildContext context) {
    final services = <_ParentService>[
      const _ParentService(
        label: 'Profile',
        icon: Icons.person_rounded,
        color: Color(0xFF7C3AED),
        page: ProfilePage(),
      ),
      const _ParentService(
        label: 'Attendance',
        icon: Icons.fact_check_rounded,
        color: Color(0xFF059669),
        page: AttendancePage(),
      ),
      const _ParentService(
        label: 'Academics',
        icon: Icons.menu_book_rounded,
        color: Color(0xFF2563EB),
        page: _ParentModulePage(
          title: 'Academics',
          child: AcademicsPage(),
        ),
      ),
      const _ParentService(
        label: 'Exams',
        icon: Icons.assignment_rounded,
        color: Color(0xFFEA580C),
        page: ExamsPage(),
      ),
      const _ParentService(
        label: 'Compare',
        icon: Icons.compare_arrows_rounded,
        color: Color(0xFF6D4AFF),
        page: ExamComparisonPage(),
      ),
      const _ParentService(
        label: 'Fees',
        icon: Icons.account_balance_wallet_rounded,
        color: orisonRed,
        page: _ParentModulePage(title: 'Fees', child: FeesPage()),
      ),
      const _ParentService(
        label: 'Hall ticket',
        icon: Icons.badge_rounded,
        color: Color(0xFF0891B2),
        page: HallTicketsPage(),
      ),
      const _ParentService(
        label: 'Homework',
        icon: Icons.edit_note_rounded,
        color: Color(0xFF4F46E5),
        page: HomeworkPage(),
      ),
      const _ParentService(
        label: 'Timetable',
        icon: Icons.calendar_month_rounded,
        color: Color(0xFFDB2777),
        page: TimetablePage(),
      ),
      const _ParentService(
        label: 'Leave',
        icon: Icons.medical_information_rounded,
        color: Color(0xFF0D9488),
        page: LeavePage(),
      ),
      const _ParentService(
        label: 'Transport',
        icon: Icons.directions_bus_filled_rounded,
        color: Color(0xFFF59E0B),
        page: TransportPage(),
      ),
      const _ParentService(
        label: 'Notices',
        icon: Icons.notifications_rounded,
        color: Color(0xFFDC2626),
        page: NotificationsPage(),
      ),
      const _ParentService(
        label: 'Help desk',
        icon: Icons.support_agent_rounded,
        color: Color(0xFF475569),
        page: HelpDeskPage(),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 14,
        childAspectRatio: .78,
      ),
      itemBuilder: (context, index) {
        final service = services[index];
        return Semantics(
          button: true,
          label: 'Open ${service.label}',
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => service.page),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: service.color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: service.color.withValues(alpha: .16),
                    ),
                  ),
                  child: Icon(service.icon, color: service.color, size: 29),
                ),
                const SizedBox(height: 8),
                Text(
                  service.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyleHelper.instance.body12BoldPlusJakartaSans,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ParentService {
  const _ParentService({
    required this.label,
    required this.icon,
    required this.color,
    required this.page,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Widget page;
}

class _ParentModulePage extends StatelessWidget {
  const _ParentModulePage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: child,
      );
}

class _ParentGreeting extends StatelessWidget {
  const _ParentGreeting({required this.profile});

  final ParentProfile profile;

  @override
  Widget build(BuildContext context) {
    final firstName = profile.name.trim().split(' ').first;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WELCOME BACK',
                style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans.copyWith(color: orisonRed, letterSpacing: 1.4),
              ),
              const SizedBox(height: 3),
              Text(
                'Good evening, $firstName',
                style: TextStyleHelper.instance.title23ExtraBoldPlusJakartaSans.copyWith(color: ink, letterSpacing: -.4),
              ),
              const SizedBox(height: 3),
              Text(
                'Here’s the latest from school.',
                style: TextStyleHelper.instance.body13RegularPlusJakartaSans.copyWith(color: Colors.black54),
              ),
            ],
          ),
        ),
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE9E9),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFFFD1D3)),
          ),
          child: Text(
            firstName.characters.first.toUpperCase(),
            style: TextStyleHelper.instance.title18BlackPlusJakartaSans.copyWith(color: orisonRed),
          ),
        ),
      ],
    );
  }
}

class _PremiumStudentCard extends StatelessWidget {
  const _PremiumStudentCard({required this.data, required this.student});

  final ParentReady data;
  final Student student;

  void _showChildPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose child',
                  style: TextStyleHelper.instance.title20ExtraBoldPlusJakartaSans),
              const SizedBox(height: 10),
              ...data.data.students.indexed.map(
                (entry) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: entry.$1 == data.selectedStudent
                        ? orisonRed
                        : const Color(0xFFF1F1F3),
                    child: Text(
                      entry.$2.name.characters.first,
                      style: TextStyle(
                        color: entry.$1 == data.selectedStudent
                            ? Colors.white
                            : ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(entry.$2.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(entry.$2.className),
                  trailing: entry.$1 == data.selectedStudent
                      ? const Icon(Icons.check_circle, color: orisonRed)
                      : null,
                  onTap: () {
                    context.read<ParentBloc>().add(StudentSelected(entry.$1));
                    Navigator.pop(sheetContext);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF19191D), Color(0xFF3D1014), Color(0xFF8B0B13)],
            stops: [0, .62, 1],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33260003),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -42,
              top: -58,
              child: _GlowOrb(size: 170, color: Color(0x33FF535A)),
            ),
            Positioned(
              left: -52,
              bottom: -92,
              child: _GlowOrb(size: 190, color: Color(0x1AFFFFFF)),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showChildPicker(context),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: .13)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              student.name.characters.first,
                              style: TextStyleHelper.instance.body16BlackPlusJakartaSans.copyWith(color: orisonRed),
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyleHelper.instance.body16ExtraBoldPlusJakartaSans.copyWith(color: Colors.white),
                                ),
                                Text(
                                  '${student.className} · Roll ${student.roll}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white60),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A36A),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'ACTIVE',
                              style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Colors.white, letterSpacing: .7),
                            ),
                          ),
                          const Icon(Icons.expand_more, color: Colors.white70),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'OUTSTANDING BALANCE',
                              style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Colors.white54, letterSpacing: 1.1),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              money.format(student.balance),
                              style: TextStyleHelper.instance.heading30BlackPlusJakartaSans.copyWith(color: Colors.white, height: 1.1, letterSpacing: -.6),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _ParentModulePage(
                              title: 'Fees',
                              child: FeesPage(),
                            ),
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: ink,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 10),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text('Pay now',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 17),
                  Divider(
                      color: Colors.white.withValues(alpha: .14), height: 1),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroMetric(
                          icon: Icons.fact_check_outlined,
                          label: 'Attendance',
                          value: '91.3%',
                        ),
                      ),
                      _HeroDivider(),
                      Expanded(
                        child: _HeroMetric(
                          icon: Icons.workspace_premium_outlined,
                          label: 'Grade',
                          value: 'A+',
                        ),
                      ),
                      _HeroDivider(),
                      Expanded(
                        child: _HeroMetric(
                          icon: Icons.leaderboard_outlined,
                          label: 'Class rank',
                          value: '#3',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white60, size: 14),
              const SizedBox(width: 5),
              Text(
                value,
                style: TextStyleHelper.instance.body16BlackPlusJakartaSans.copyWith(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white54)),
        ],
      );
}

class _HeroDivider extends StatelessWidget {
  const _HeroDivider();
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 28,
        color: Colors.white12,
      );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: TextStyleHelper.instance.title18ExtraBoldPlusJakartaSans);
}

