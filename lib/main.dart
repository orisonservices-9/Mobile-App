import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:orison_parent_app/app/app.dart';
import 'package:orison_parent_app/core/data/repositories/orison_repository.dart';
import 'package:orison_parent_app/leadership/core/bloc/leadership_bloc.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/teacher/core/bloc/teacher_bloc.dart';

void main() {
  final repository = DemoOrisonRepository();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(repository)),
        BlocProvider(create: (_) => ParentBloc(repository)),
        BlocProvider(create: (_) => TeacherBloc(repository)),
        BlocProvider(create: (_) => LeadershipBloc(repository)),
      ],
      child: const OrisonParentApp(),
    ),
  );
}
