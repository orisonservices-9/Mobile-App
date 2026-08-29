import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_more_event.dart';
import 'leadership_more_state.dart';

export 'leadership_more_event.dart';
export 'leadership_more_state.dart';

class LeadershipMoreBloc extends Bloc<LeadershipMoreEvent, LeadershipMoreState> {
  LeadershipMoreBloc() : super(LeadershipMoreInitial()) {
    on<LeadershipMoreStarted>((event, emit) {});
  }
}
