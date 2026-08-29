import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_calendar_event.dart';
import 'leadership_calendar_state.dart';

export 'leadership_calendar_event.dart';
export 'leadership_calendar_state.dart';

class LeadershipCalendarBloc extends Bloc<LeadershipCalendarEvent, LeadershipCalendarState> {
  LeadershipCalendarBloc() : super(LeadershipCalendarInitial()) {
    on<LeadershipCalendarStarted>((event, emit) {});
  }
}
