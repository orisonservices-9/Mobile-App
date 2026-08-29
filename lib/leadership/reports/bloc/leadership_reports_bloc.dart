import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_reports_event.dart';
import 'leadership_reports_state.dart';

export 'leadership_reports_event.dart';
export 'leadership_reports_state.dart';

class LeadershipReportsBloc extends Bloc<LeadershipReportsEvent, LeadershipReportsState> {
  LeadershipReportsBloc() : super(LeadershipReportsInitial()) {
    on<LeadershipReportsStarted>((event, emit) {});
  }
}
