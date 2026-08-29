import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_insights_event.dart';
import 'leadership_insights_state.dart';

export 'leadership_insights_event.dart';
export 'leadership_insights_state.dart';

class LeadershipInsightsBloc extends Bloc<LeadershipInsightsEvent, LeadershipInsightsState> {
  LeadershipInsightsBloc() : super(LeadershipInsightsInitial()) {
    on<LeadershipInsightsStarted>((event, emit) {});
  }
}
