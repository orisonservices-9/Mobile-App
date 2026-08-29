import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:orison_parent_app/app/routes/app_routes.dart';
import 'package:orison_parent_app/core/theme/app_theme.dart';
import 'package:orison_parent_app/core/utils/brand_config.dart';
import 'package:orison_parent_app/leadership/home/leadership_home_shell.dart';
import 'package:orison_parent_app/leadership/core/bloc/leadership_bloc.dart';
import 'package:orison_parent_app/parent/home/home_shell.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/shared/auth/login_screen.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/shared/splash/splash_screen.dart';
import 'package:orison_parent_app/teacher/home/teacher_home_shell.dart';
import 'package:orison_parent_app/teacher/core/bloc/teacher_bloc.dart';

class OrisonParentApp extends StatefulWidget {
  const OrisonParentApp({super.key});

  @override
  State<OrisonParentApp> createState() => _OrisonParentAppState();
}

class _OrisonParentAppState extends State<OrisonParentApp> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: SchoolBrand.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routes: AppRoutes.routes,
      home: _showSplash
          ? SplashScreen(
              onComplete: () {
                if (mounted) {
                  setState(() {
                    _showSplash = false;
                  });
                }
              },
            )
          : BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is Authenticated) {
                  if (state.session.isDirector) {
                    final leadershipBloc = context.read<LeadershipBloc>();
                    if (leadershipBloc.state is LeadershipInitial) {
                      leadershipBloc.add(LeadershipLoaded(state.session.userId));
                    }
                    return const LeadershipHomeShell();
                  }
                  if (state.session.isTeacher) {
                    final teacherBloc = context.read<TeacherBloc>();
                    if (teacherBloc.state is TeacherInitial) {
                      teacherBloc.add(TeacherLoaded(state.session.userId));
                    }
                    return const TeacherHomeShell();
                  }
                  final parentBloc = context.read<ParentBloc>();
                  if (parentBloc.state is ParentInitial) {
                    parentBloc.add(ParentLoaded());
                  }
                  return const HomeShell();
                }
                return const LoginScreen();
              },
            ),
    );
  }
}
