import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_attendance_event.dart';
import 'leadership_attendance_state.dart';

export 'leadership_attendance_event.dart';
export 'leadership_attendance_state.dart';

class LeadershipAttendanceBloc extends Bloc<LeadershipAttendanceEvent, LeadershipAttendanceState> {
  LeadershipAttendanceBloc() : super(LeadershipAttendanceInitial()) {
    on<LeadershipAttendanceStarted>((event, emit) {});
  }
}
