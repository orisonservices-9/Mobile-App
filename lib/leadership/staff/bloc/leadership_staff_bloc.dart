import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_staff_event.dart';
import 'leadership_staff_state.dart';

export 'leadership_staff_event.dart';
export 'leadership_staff_state.dart';

class LeadershipStaffBloc extends Bloc<LeadershipStaffEvent, LeadershipStaffState> {
  LeadershipStaffBloc() : super(LeadershipStaffInitial()) {
    on<LeadershipStaffStarted>((event, emit) {});
  }
}
