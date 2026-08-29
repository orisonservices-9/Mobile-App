import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_timetable_event.dart';
import 'teacher_timetable_state.dart';

export 'teacher_timetable_event.dart';
export 'teacher_timetable_state.dart';

class TeacherTimetableBloc extends Bloc<TeacherTimetableEvent, TeacherTimetableState> {
  TeacherTimetableBloc() : super(TeacherTimetableInitial()) {
    on<TeacherTimetableStarted>((event, emit) {});
  }
}
