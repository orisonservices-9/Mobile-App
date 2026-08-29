import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_service_escalations_event.dart';
import 'leadership_service_escalations_state.dart';

export 'leadership_service_escalations_event.dart';
export 'leadership_service_escalations_state.dart';

class LeadershipServiceEscalationsBloc extends Bloc<LeadershipServiceEscalationsEvent, LeadershipServiceEscalationsState> {
  LeadershipServiceEscalationsBloc() : super(LeadershipServiceEscalationsInitial()) {
    on<LeadershipServiceEscalationsStarted>((event, emit) {});
  }
}
