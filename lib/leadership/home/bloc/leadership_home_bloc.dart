import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_home_event.dart';
import 'leadership_home_state.dart';

export 'leadership_home_event.dart';
export 'leadership_home_state.dart';

class LeadershipHomeBloc extends Bloc<LeadershipHomeEvent, LeadershipHomeState> {
  LeadershipHomeBloc() : super(LeadershipHomeInitial()) {
    on<LeadershipHomeStarted>((event, emit) {});
  }
}
