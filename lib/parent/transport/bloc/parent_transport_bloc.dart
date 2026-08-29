import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_transport_event.dart';
import 'parent_transport_state.dart';

export 'parent_transport_event.dart';
export 'parent_transport_state.dart';

class ParentTransportBloc extends Bloc<ParentTransportEvent, ParentTransportState> {
  ParentTransportBloc() : super(ParentTransportInitial()) {
    on<ParentTransportStarted>((event, emit) {});
  }
}
