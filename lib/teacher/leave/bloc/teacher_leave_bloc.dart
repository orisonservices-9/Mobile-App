import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_leave_event.dart';
import 'teacher_leave_state.dart';

export 'teacher_leave_event.dart';
export 'teacher_leave_state.dart';

class TeacherLeaveBloc extends Bloc<TeacherLeaveEvent, TeacherLeaveState> {
  TeacherLeaveBloc() : super(TeacherLeaveInitial()) {
    on<TeacherLeaveStarted>((event, emit) {});
  }
}
