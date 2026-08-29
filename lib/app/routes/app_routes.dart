import 'package:flutter/material.dart';

import 'package:orison_parent_app/leadership/home/leadership_home_shell.dart';
import 'package:orison_parent_app/parent/home/home_shell.dart';
import 'package:orison_parent_app/shared/auth/login_screen.dart';
import 'package:orison_parent_app/teacher/home/teacher_home_shell.dart';

class AppRoutes {
  static const login = '/login';
  static const parentHome = '/parent/home';
  static const teacherHome = '/teacher/home';
  static const leadershipHome = '/leadership/home';

  static Map<String, WidgetBuilder> get routes => {
        login: (context) => const LoginScreen(),
        parentHome: (context) => const HomeShell(),
        teacherHome: (context) => const TeacherHomeShell(),
        leadershipHome: (context) => const LeadershipHomeShell(),
      };
}
