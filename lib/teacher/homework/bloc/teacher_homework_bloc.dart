import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_homework_event.dart';
import 'teacher_homework_state.dart';

export 'teacher_homework_event.dart';
export 'teacher_homework_state.dart';

class TeacherHomeworkBloc extends Bloc<TeacherHomeworkEvent, TeacherHomeworkState> {
  TeacherHomeworkBloc() : super(TeacherHomeworkInitial()) {
    on<TeacherHomeworkStarted>((event, emit) {});
  }
}
