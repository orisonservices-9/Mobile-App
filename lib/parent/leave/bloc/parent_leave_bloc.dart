import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_leave_event.dart';
import 'parent_leave_state.dart';

export 'parent_leave_event.dart';
export 'parent_leave_state.dart';

class ParentLeaveBloc extends Bloc<ParentLeaveEvent, ParentLeaveState> {
  ParentLeaveBloc() : super(ParentLeaveInitial()) {
    on<ParentLeaveStarted>((event, emit) {});
  }
}
