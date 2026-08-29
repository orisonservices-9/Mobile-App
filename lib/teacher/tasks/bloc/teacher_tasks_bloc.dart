import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_tasks_event.dart';
import 'teacher_tasks_state.dart';

export 'teacher_tasks_event.dart';
export 'teacher_tasks_state.dart';

class TeacherTasksBloc extends Bloc<TeacherTasksEvent, TeacherTasksState> {
  TeacherTasksBloc() : super(TeacherTasksInitial()) {
    on<TeacherTasksStarted>((event, emit) {});
  }
}
