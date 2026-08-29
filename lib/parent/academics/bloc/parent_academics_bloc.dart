import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_academics_event.dart';
import 'parent_academics_state.dart';

export 'parent_academics_event.dart';
export 'parent_academics_state.dart';

class ParentAcademicsBloc extends Bloc<ParentAcademicsEvent, ParentAcademicsState> {
  ParentAcademicsBloc() : super(ParentAcademicsInitial()) {
    on<ParentAcademicsStarted>((event, emit) {});
  }
}
