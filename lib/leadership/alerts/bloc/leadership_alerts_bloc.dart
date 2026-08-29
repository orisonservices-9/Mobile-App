import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_alerts_event.dart';
import 'leadership_alerts_state.dart';

export 'leadership_alerts_event.dart';
export 'leadership_alerts_state.dart';

class LeadershipAlertsBloc extends Bloc<LeadershipAlertsEvent, LeadershipAlertsState> {
  LeadershipAlertsBloc() : super(LeadershipAlertsInitial()) {
    on<LeadershipAlertsStarted>((event, emit) {});
  }
}
