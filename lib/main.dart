import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'src/app.dart';
import 'src/data/orison_repository.dart';
import 'src/state/auth_bloc.dart';
import 'src/state/parent_bloc.dart';
import 'src/state/teacher_bloc.dart';
import 'src/state/leadership_bloc.dart';
import 'src/services/app_settings.dart';
import 'src/services/notification_service.dart';
import 'src/services/offline_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.load();
  await NotificationService.init();
  final repository = DemoOrisonRepository();
  await OfflineService.start(repository);
  runApp(
    RepositoryProvider<OrisonRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(repository)),
          BlocProvider(create: (_) => ParentBloc(repository)),
          BlocProvider(create: (_) => TeacherBloc(repository)),
          BlocProvider(create: (_) => LeadershipBloc(repository)),
        ],
        child: const OrisonParentApp(),
      ),
    ),
  );
}
