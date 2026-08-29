import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_academics_event.dart';
import 'leadership_academics_state.dart';

export 'leadership_academics_event.dart';
export 'leadership_academics_state.dart';

class LeadershipAcademicsBloc extends Bloc<LeadershipAcademicsEvent, LeadershipAcademicsState> {
  LeadershipAcademicsBloc() : super(LeadershipAcademicsInitial()) {
    on<LeadershipAcademicsStarted>((event, emit) {});
  }
}
