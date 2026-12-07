import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/strings.dart';
import 'models/app_session.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/teacher_home_shell.dart';
import 'screens/leadership_home_shell.dart';
import 'school_brand.dart';
import 'services/app_settings.dart';
import 'services/biometric_service.dart';
import 'services/notification_service.dart';
import 'services/offline_service.dart';
import 'services/session_store.dart';
import 'state/auth_bloc.dart';
import 'state/parent_bloc.dart';
import 'state/teacher_bloc.dart';
import 'state/leadership_bloc.dart';
import 'theme.dart';
import 'widgets/notice_watcher.dart';
import 'widgets/offline_banner.dart';

/// Dark mode: the screens were designed with fixed light colours, so dark mode
/// is drawn by inverting brightness while keeping each colour's hue (the same
/// technique as CSS `invert(1) hue-rotate(180deg)`). Brand indigo stays indigo,
/// white cards become near-black, dark text becomes near-white.
const _darkModeMatrix = <double>[
  0.517,
  -1.287,
  -0.130,
  0,
  249.5,
  -0.383,
  -0.387,
  -0.130,
  0,
  249.5,
  -0.383,
  -1.287,
  0.770,
  0,
  249.5,
  0,
  0,
  0,
  1,
  0,
];

class OrisonParentApp extends StatelessWidget {
  const OrisonParentApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppSettings.instance,
        builder: (context, _) {
          final settings = AppSettings.instance;
          final platformDark =
              MediaQuery.platformBrightnessOf(context) == Brightness.dark;
          final dark = settings.themeMode == ThemeMode.dark ||
              (settings.themeMode == ThemeMode.system && platformDark);
          return MaterialApp(
            // Rebuild every screen when the language changes so tr() picks it up.
            // Also rebuild when the look changes (Settings › Look) so every colour updates.
            key: ValueKey('${settings.languageCode}-${settings.uiStyle}-${settings.customAccent}-${settings.customGradient}'),
            title: SchoolBrand.appName,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(invertedDark: dark),
            locale: settings.locale,
            supportedLocales: const [Locale('en'), Locale('te'), Locale('hi')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) {
              Widget app = MediaQuery.withClampedTextScaling(
                minScaleFactor: 1.0,
                maxScaleFactor: 1.3,
                child: child ?? const SizedBox.shrink(),
              );
              if (dark) {
                app = ColorFiltered(
                  colorFilter: const ColorFilter.matrix(_darkModeMatrix),
                  child: app,
                );
              }
              return OfflineBanner(child: app);
            },
            home: const _AuthGate(),
          );
        },
      );
}

/// Decides what to show: fingerprint unlock, OTP login or the role workspace.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  AppSession? saved;
  bool skipUnlock = false;

  @override
  void initState() {
    super.initState();
    saved = AppSettings.instance.biometricEnabled ? SessionStore.read() : null;
    NotificationService.requestPermission();
  }

  Future<void> _onAuthChanged(BuildContext context, AuthState state) async {
    if (state is Authenticated) {
      await SessionStore.save(state.session);
      if (!context.mounted) return;
      await _offerBiometric(context);
    } else if (state is AuthSignedOut) {
      await SessionStore.clear();
      await AppSettings.instance.resetBiometric();
      setState(() => saved = null);
    }
  }

  Future<void> _offerBiometric(BuildContext context) async {
    final settings = AppSettings.instance;
    if (settings.biometricPrompted || !await BiometricService.isAvailable()) {
      return;
    }
    if (!context.mounted) return;
    final enable = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.fingerprint_rounded, size: 40),
        title: Text(tr('Enable fingerprint unlock?')),
        content: Text(tr(
            'Next time, open the app with your fingerprint or face instead of an OTP.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr('Not now'))),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(tr('Enable'))),
        ],
      ),
    );
    await settings.setBiometricEnabled(enable ?? false);
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            (current is Authenticated && previous is! Authenticated) ||
            (current is AuthSignedOut && previous is Authenticated),
        listener: _onAuthChanged,
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) {
              final userId = state.session.userId;
              if (state.session.isDirector) {
                final leadershipBloc = context.read<LeadershipBloc>();
                if (leadershipBloc.state is LeadershipInitial) {
                  leadershipBloc.add(LeadershipLoaded(userId));
                }
                return const LeadershipHomeShell();
              }
              if (state.session.isTeacher) {
                final teacherBloc = context.read<TeacherBloc>();
                if (teacherBloc.state is TeacherInitial) {
                  teacherBloc.add(TeacherLoaded(userId));
                }
                return const TeacherHomeShell();
              }
              final parentBloc = context.read<ParentBloc>();
              if (parentBloc.state is ParentInitial) {
                parentBloc.add(ParentLoaded());
              }
              return const NoticeWatcher(child: HomeShell());
            }
            final session = saved;
            if (session != null && !skipUnlock && state is! AuthLoading) {
              return _UnlockScreen(
                session: session,
                onUnlocked: () =>
                    context.read<AuthBloc>().add(SessionRestored(session)),
                onUseOtp: () => setState(() => skipUnlock = true),
              );
            }
            return const LoginScreen();
          },
        ),
      );
}

class _UnlockScreen extends StatefulWidget {
  const _UnlockScreen(
      {required this.session,
      required this.onUnlocked,
      required this.onUseOtp});
  final AppSession session;
  final VoidCallback onUnlocked;
  final VoidCallback onUseOtp;

  @override
  State<_UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<_UnlockScreen> {
  bool busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (busy) return;
    setState(() => busy = true);
    final ok = await BiometricService.unlock(tr('Unlock Orison School'));
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) {
      // Sync anything saved offline as soon as the user is back in.
      OfflineService.instance.check();
      widget.onUnlocked();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(children: [
              const Spacer(),
              const SchoolLogo(size: 72),
              const SizedBox(height: 20),
              Text(tr('Welcome back'),
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(widget.session.name,
                  style:
                      const TextStyle(fontSize: 16, color: Color(0xFF68758A))),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56)),
                  onPressed: busy ? null : _unlock,
                  icon: const Icon(Icons.fingerprint_rounded, size: 28),
                  label: Text(tr('Unlock with fingerprint'),
                      style: const TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                  onPressed: widget.onUseOtp,
                  child: Text(tr('Use OTP instead'))),
              const Spacer(flex: 2),
            ]),
          ),
        ),
      );
}
