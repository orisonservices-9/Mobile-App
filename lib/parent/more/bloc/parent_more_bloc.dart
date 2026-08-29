import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_more_event.dart';
import 'parent_more_state.dart';

export 'parent_more_event.dart';
export 'parent_more_state.dart';

class ParentMoreBloc extends Bloc<ParentMoreEvent, ParentMoreState> {
  ParentMoreBloc() : super(ParentMoreInitial()) {
    on<ParentMoreStarted>((event, emit) {});
  }
}
