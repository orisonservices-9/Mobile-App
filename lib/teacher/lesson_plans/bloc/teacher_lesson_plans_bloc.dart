import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_lesson_plans_event.dart';
import 'teacher_lesson_plans_state.dart';

export 'teacher_lesson_plans_event.dart';
export 'teacher_lesson_plans_state.dart';

class TeacherLessonPlansBloc extends Bloc<TeacherLessonPlansEvent, TeacherLessonPlansState> {
  TeacherLessonPlansBloc() : super(TeacherLessonPlansInitial()) {
    on<TeacherLessonPlansStarted>((event, emit) {});
  }
}
