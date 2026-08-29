import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_admissions_event.dart';
import 'leadership_admissions_state.dart';

export 'leadership_admissions_event.dart';
export 'leadership_admissions_state.dart';

class LeadershipAdmissionsBloc extends Bloc<LeadershipAdmissionsEvent, LeadershipAdmissionsState> {
  LeadershipAdmissionsBloc() : super(LeadershipAdmissionsInitial()) {
    on<LeadershipAdmissionsStarted>((event, emit) {});
  }
}
