import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_transport_event.dart';
import 'leadership_transport_state.dart';

export 'leadership_transport_event.dart';
export 'leadership_transport_state.dart';

class LeadershipTransportBloc extends Bloc<LeadershipTransportEvent, LeadershipTransportState> {
  LeadershipTransportBloc() : super(LeadershipTransportInitial()) {
    on<LeadershipTransportStarted>((event, emit) {});
  }
}
