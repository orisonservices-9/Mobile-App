import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_timetable_event.dart';
import 'parent_timetable_state.dart';

export 'parent_timetable_event.dart';
export 'parent_timetable_state.dart';

class ParentTimetableBloc extends Bloc<ParentTimetableEvent, ParentTimetableState> {
  ParentTimetableBloc() : super(ParentTimetableInitial()) {
    on<ParentTimetableStarted>((event, emit) {});
  }
}
