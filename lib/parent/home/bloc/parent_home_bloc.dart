import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_home_event.dart';
import 'parent_home_state.dart';

export 'parent_home_event.dart';
export 'parent_home_state.dart';

class ParentHomeBloc extends Bloc<ParentHomeEvent, ParentHomeState> {
  ParentHomeBloc() : super(ParentHomeInitial()) {
    on<ParentHomeStarted>((event, emit) {});
  }
}
