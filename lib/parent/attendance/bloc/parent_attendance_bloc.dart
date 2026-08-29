import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_attendance_event.dart';
import 'parent_attendance_state.dart';

export 'parent_attendance_event.dart';
export 'parent_attendance_state.dart';

class ParentAttendanceBloc extends Bloc<ParentAttendanceEvent, ParentAttendanceState> {
  ParentAttendanceBloc() : super(ParentAttendanceInitial()) {
    on<ParentAttendanceStarted>((event, emit) {});
  }
}
