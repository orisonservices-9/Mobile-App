import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_marks_event.dart';
import 'teacher_marks_state.dart';

export 'teacher_marks_event.dart';
export 'teacher_marks_state.dart';

class TeacherMarksBloc extends Bloc<TeacherMarksEvent, TeacherMarksState> {
  TeacherMarksBloc() : super(TeacherMarksInitial()) {
    on<TeacherMarksStarted>((event, emit) {});
  }
}
