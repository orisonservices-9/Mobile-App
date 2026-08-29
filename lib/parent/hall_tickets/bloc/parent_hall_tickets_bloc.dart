import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_hall_tickets_event.dart';
import 'parent_hall_tickets_state.dart';

export 'parent_hall_tickets_event.dart';
export 'parent_hall_tickets_state.dart';

class ParentHallTicketsBloc extends Bloc<ParentHallTicketsEvent, ParentHallTicketsState> {
  ParentHallTicketsBloc() : super(ParentHallTicketsInitial()) {
    on<ParentHallTicketsStarted>((event, emit) {});
  }
}
