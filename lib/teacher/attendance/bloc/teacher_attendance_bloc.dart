import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_attendance_event.dart';
import 'teacher_attendance_state.dart';

export 'teacher_attendance_event.dart';
export 'teacher_attendance_state.dart';

class TeacherAttendanceBloc extends Bloc<TeacherAttendanceEvent, TeacherAttendanceState> {
  TeacherAttendanceBloc() : super(TeacherAttendanceInitial()) {
    on<TeacherAttendanceStarted>((event, emit) {});
  }
}
