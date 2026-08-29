import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_fees_event.dart';
import 'parent_fees_state.dart';

export 'parent_fees_event.dart';
export 'parent_fees_state.dart';

class ParentFeesBloc extends Bloc<ParentFeesEvent, ParentFeesState> {
  ParentFeesBloc() : super(ParentFeesInitial()) {
    on<ParentFeesStarted>((event, emit) {});
  }
}
