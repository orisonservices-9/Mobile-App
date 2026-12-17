import 'package:flutter/material.dart';
import '../school_brand.dart';
import '../look.dart';
import '../l10n/strings.dart';
import '../widgets/session_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../state/auth_bloc.dart';
import '../state/parent_bloc.dart';
import 'parent_pages.dart';
import 'parent_control_pages.dart';
import 'connected_workflows.dart';
import 'parent_school_services.dart';
import '../widgets/app_preferences_section.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) => BlocConsumer<ParentBloc, ParentState>(
        listenWhen: (a, b) => b is ParentReady && b.message != null,
        listener: (context, state) {
          if (state is ParentReady && state.message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        builder: (context, state) {
          if (state is ParentLoading || state is ParentInitial) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          if (state is ParentFailure) {
            return Scaffold(
                body: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(state.message),
              TextButton(
                  onPressed: () =>
                      context.read<ParentBloc>().add(ParentLoaded()),
                  child: Text(tr('Retry')))
            ])));
          }
          final ready = state as ParentReady;
          final pages = [
            DashboardPage(data: ready),
            const AcademicsPage(),
            const FeesPage(),
            const MorePage()
          ];
          return Scaffold(
            appBar: AppBar(
              title: const Text('ORISON',
                  style: TextStyle(
                      fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              actions: [
                PopupMenuButton<int>(
                  tooltip: tr('Switch child'),
                  icon: const Icon(Icons.switch_account_rounded),
                  onSelected: (value) =>
                      context.read<ParentBloc>().add(StudentSelected(value)),
                  itemBuilder: (_) => ready.data.students
                      .asMap()
                      .entries
                      .map((entry) => PopupMenuItem(
                            value: entry.key,
                            child: Row(children: [
                              Icon(
                                  entry.key == ready.selectedStudent
                                      ? Icons.check_circle_rounded
                                      : Icons.person_outline_rounded,
                                  color: entry.key == ready.selectedStudent
                                      ? const Color(0xFF07966C)
                                      : null),
                              const SizedBox(width: 9),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(entry.value.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    Text(entry.value.className,
                                        style: const TextStyle(fontSize: 12)),
                                  ]),
                            ]),
                          ))
                      .toList(),
                ),
                IconButton(
                    tooltip: 'School notices',
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const NotificationsPage())),
                    icon: Badge(
                        label: Text(
                            '${ready.data.notices.where((e) => e.unread).length}'),
                        child: const Icon(Icons.notifications_none_rounded))),
                IconButton(
                  tooltip: tr('Settings'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  ),
                  icon: const Icon(Icons.settings_outlined),
                ),
                const SizedBox(width: 6)
              ],
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                final bloc = context.read<ParentBloc>();
                bloc.add(ParentRefreshed());
                await bloc.stream.firstWhere((s) => s is ParentReady).timeout(
                    const Duration(seconds: 6),
                    onTimeout: () => bloc.state);
              },
              child: IndexedStack(index: index, children: pages),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (value) => setState(() => index = value),
              destinations: [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: tr('Home')),
                NavigationDestination(
                    icon: Icon(Icons.school_outlined),
                    selectedIcon: Icon(Icons.school),
                    label: tr('Academics')),
                NavigationDestination(
                    icon: Icon(Icons.account_balance_wallet_outlined),
                    selectedIcon: Icon(Icons.account_balance_wallet),
                    label: tr('Fees')),
                NavigationDestination(
                    icon: Icon(Icons.grid_view_outlined),
                    selectedIcon: Icon(Icons.grid_view),
                    label: tr('More')),
              ],
            ),
          );
        },
      );
}

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ready = context.watch<ParentBloc>().state as ParentReady;
    final pendingHomework =
        ready.data.homework.where((item) => !item.completed).length;
    final unread = ready.data.notices.where((item) => item.unread).length;
    final learning = <_MoreService>[
      _MoreService(
          Icons.school_rounded,
          tr('Academics'),
          tr('Performance & insights'),
          Color(0xFF3157C8),
          _MoreModulePage(title: tr('Academics'), child: AcademicsPage())),
      _MoreService(Icons.fact_check_rounded, tr('Attendance'),
          tr('Calendar & trends'), Color(0xFF07966C), AttendancePage()),
      _MoreService(Icons.sensor_door_rounded, tr('Arrival alerts'),
          tr('Arrived & left school'), Color(0xFF0F766E), ParentArrivalAlertsPage()),
      _MoreService(Icons.edit_note_rounded, tr('Homework'),
          tr('Track work status'), Color(0xFF5B52D9), HomeworkPage()),
      _MoreService(
          Icons.menu_book_rounded,
          tr('Class diary'),
          tr('What was taught today'),
          Color(0xFF087E8B),
          ParentClassDiaryPage()),
      _MoreService(Icons.calendar_month_rounded, tr('Timetable'),
          tr('Daily class plan'), Color(0xFFDB2777), TimetablePage()),
      _MoreService(Icons.assignment_rounded, tr('Exams'),
          tr('Schedule & results'), Color(0xFFE56B38), ExamsPage()),
      _MoreService(Icons.compare_arrows_rounded, tr('Compare exams'),
          tr('Progress comparison'), Color(0xFF7C3AED), ExamComparisonPage()),
    ];
    final services = <_MoreService>[
      _MoreService(
          Icons.task_alt_rounded,
          tr('Action required'),
          tr('Everything due in one place'),
          SchoolBrand.primary,
          ParentActionCenterPage()),
      _MoreService(
          Icons.event_rounded,
          tr('School calendar'),
          tr('Exams, fees, PTMs & events'),
          Color(0xFF2563EB),
          ParentSchoolCalendarPage()),
      _MoreService(
          Icons.groups_rounded,
          tr('Book PTM slot'),
          tr('Meet your child\'s teachers'),
          const Color(0xFF8A43C6),
          ParentPtmBookingPage(
              parentName: ready.data.profile.name,
              studentName: ready.student.name)),
      _MoreService(
          Icons.health_and_safety_rounded,
          tr('Consent & safety'),
          tr('Pickup, medical & permissions'),
          Color(0xFF059669),
          ParentConsentSafetyPage()),
      _MoreService(
          Icons.forum_rounded,
          tr('Contact school'),
          tr('Secure department messages'),
          Color(0xFF7C3AED),
          ParentCommunicationPage()),
      _MoreService(Icons.badge_rounded, tr('Hall tickets'),
          tr('Current & previous'), Color(0xFF0891B2), HallTicketsPage()),
      _MoreService(
          Icons.account_balance_wallet_rounded,
          tr('Fees'),
          tr('Payments & receipts'),
          SchoolBrand.primary,
          _MoreModulePage(title: tr('Fees'), child: FeesPage())),
      _MoreService(Icons.medical_information_rounded, tr('Apply leave'),
          tr('Requests & status'), Color(0xFF0D9488), LeavePage()),
      _MoreService(Icons.directions_bus_filled_rounded, tr('Transport'),
          tr('Live bus & route'), Color(0xFFF59E0B), TransportPage()),
      _MoreService(Icons.notifications_active_rounded, tr('Notices'),
          tr('School announcements'), Color(0xFFDC4764), NotificationsPage()),
      _MoreService(Icons.support_agent_rounded, tr('Help desk'),
          tr('School & app support'), Color(0xFF475569), HelpDeskPage()),
      _MoreService(Icons.person_rounded, tr('Parent profile'),
          tr('Contact & children'), Color(0xFF8A43C6), ProfilePage()),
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
        _MoreSectionHeader(
          title: tr('Learning & progress'),
          subtitle: tr('Everything related to your child’s academics'),
        ),
        const SizedBox(height: 11),
        _MoreServicesGrid(items: learning),
        const SizedBox(height: 23),
        _MoreSectionHeader(
          title: tr('Parent services'),
          subtitle: tr('Requests, payments, travel and communication'),
        ),
        const SizedBox(height: 11),
        _MoreServicesGrid(items: services),
        const SizedBox(height: 23),
        _MoreSectionHeader(
          title: tr('School services'),
          subtitle: tr('APAAR ID, ID card, certificates, library, hostel and more'),
        ),
        const SizedBox(height: 11),
        _MoreServicesGrid(items: [
          _MoreService(Icons.badge_rounded, tr('APAAR ID'), tr('Student ID & consent'),
              SchoolBrand.primary, ParentApaarPage(student: ready.student)),
          _MoreService(Icons.contact_page_rounded, tr('Digital ID card'), tr('Show at gate & library'),
              const Color(0xFF7C3AED), ParentIdCardPage(student: ready.student, parentMobile: ready.data.profile.mobile)),
          _MoreService(Icons.workspace_premium_rounded, tr('Certificates'), tr('Bonafide, TC, study'),
              const Color(0xFF0D9488), const ParentCertificatesPage()),
          _MoreService(Icons.local_library_rounded, tr('Library'), tr('Books & due dates'),
              const Color(0xFF2563EB), const ParentLibraryPage()),
          _MoreService(Icons.bed_rounded, tr('Hostel'), tr('Room, warden & outpass'),
              const Color(0xFFDB2777), const ParentHostelPage()),
          _MoreService(Icons.photo_library_rounded, tr('Events & gallery'), tr('Upcoming events & photos'),
              const Color(0xFFF59E0B), const ParentGalleryPage()),
          _MoreService(Icons.rate_review_rounded, tr('Surveys & feedback'), tr('Share your opinion'),
              const Color(0xFF059669), const ParentSurveysPage()),
        ]),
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
                      Text(tr('App & account settings'),
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800)),
                      SizedBox(height: 2),
                      Text('Preferences, privacy, support and logout',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 11.5)),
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
          gradient: AppLook.gradient(AppLook.gradient(LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1C1B28), Color(0xFF3A294E), Color(0xFF7D2944)],
          ))),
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
                    const Text('PARENT SERVICE CENTER',
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1)),
                    const SizedBox(height: 3),
                    Text('$studentName’s school life',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900)),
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
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 11)),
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
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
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
          // Fixed, compact height that still fits a two-line title at larger text sizes
          mainAxisExtent: 92,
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12.5, height: 1.15, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Color(0xFF7B8796),
                              fontSize: 11,
                              height: 1.25)),
                    ],
                  ),
                ),
              ]),
            ),
          );
        },
      );
}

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
              child: Text(tr('Preferred language'),
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 10),
            for (final language in ['English', 'Telugu', 'Hindi'])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: language == preferredLanguage
                      ? SchoolBrand.primary
                      : const Color(0xFFF1F2F4),
                  child: Icon(Icons.translate_rounded,
                      color: language == preferredLanguage
                          ? Colors.white
                          : const Color(0xFF64748B)),
                ),
                title: Text(language,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: language == preferredLanguage
                    ? Icon(Icons.check_circle_rounded,
                        color: SchoolBrand.primary)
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
                color: SchoolBrand.primary.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.shield_outlined,
                  color: SchoolBrand.primary, size: 26),
            ),
            const SizedBox(height: 13),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF64748B), fontSize: 12.5, height: 1.55)),
            const SizedBox(height: 17),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Got it'),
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
            CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFFFFECEC),
              child: Icon(Icons.logout_rounded,
                  color: SchoolBrand.primary, size: 27),
            ),
            const SizedBox(height: 13),
            Text(tr('Log out of Orison?'),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text(
              'You will need your registered mobile number and OTP to sign in again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFF64748B), fontSize: 12.5, height: 1.45),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(tr('Stay logged in')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(tr('Log out')),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
    if (logout == true && mounted) {
      final auth = context.read<AuthBloc>();
      closeAllPages(context);
      auth.add(SignedOut());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = context.watch<ParentBloc>().state as ParentReady;
    final profile = ready.data.profile;
    final mobile = profile.mobile.length >= 4
        ? '••••••${profile.mobile.substring(profile.mobile.length - 4)}'
        : profile.mobile;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(title: Text(tr('Settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 34),
        children: [
          const AppPreferencesSection(),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: AppLook.gradient(AppLook.gradient(LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E1B4B), Color(0xFF3730A3)],
              ))),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF312E81).withValues(alpha: .2),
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
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text('${profile.relationship} · $mobile',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 12)),
                      const SizedBox(height: 7),
                      Text('Viewing ${ready.student.name}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Color(0xFFFFC4C8),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700)),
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
              title: tr('Parent profile'),
              subtitle: tr('Personal, contact and emergency details'),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProfilePage())),
            ),
            _SettingsAction(
              icon: Icons.family_restroom_rounded,
              color: const Color(0xFF3157C8),
              title: tr('Linked children'),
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
              icon: Icons.chat_outlined,
              color: const Color(0xFF07966C),
              title: tr('WhatsApp updates'),
              subtitle: tr('Fee reminders and urgent messages'),
              value: whatsAppUpdates,
              onChanged: (value) {
                setState(() => whatsAppUpdates = value);
                _persistPreferences();
              },
            ),
            _SettingsSwitch(
              icon: Icons.alternate_email_rounded,
              color: const Color(0xFF3157C8),
              title: tr('Email updates'),
              subtitle: tr('Reports, receipts and newsletters'),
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
              title: tr('Help desk'),
              subtitle: 'School callback or Orison app support',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const HelpDeskPage())),
            ),
            _SettingsAction(
              icon: Icons.shield_outlined,
              color: const Color(0xFF07966C),
              title: tr('Privacy & data'),
              subtitle: 'How parent and student information is protected',
              onTap: () => _showInformation(
                title: tr('Privacy & data'),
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
              foregroundColor: SchoolBrand.primary,
              side: const BorderSide(color: Color(0xFFF0B6B9)),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out of this account',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          const Text('ORISON · Secure parent access',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .8)),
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
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900));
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
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF7B8796), fontSize: 11.5)),
        trailing: value == null
            ? const Icon(Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8), size: 19)
            : Row(mainAxisSize: MainAxisSize.min, children: [
                Text(value!,
                    style: TextStyle(
                        color: color,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800)),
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
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF7B8796), fontSize: 11.5)),
        trailing: Switch.adaptive(value: value, onChanged: onChanged),
      );
}
