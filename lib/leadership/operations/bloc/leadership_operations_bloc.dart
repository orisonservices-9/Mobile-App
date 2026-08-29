import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_operations_event.dart';
import 'leadership_operations_state.dart';

export 'leadership_operations_event.dart';
export 'leadership_operations_state.dart';

class LeadershipOperationsBloc extends Bloc<LeadershipOperationsEvent, LeadershipOperationsState> {
  LeadershipOperationsBloc() : super(LeadershipOperationsInitial()) {
    on<LeadershipOperationsStarted>((event, emit) {});
  }
}
