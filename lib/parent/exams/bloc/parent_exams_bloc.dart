import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_exams_event.dart';
import 'parent_exams_state.dart';

export 'parent_exams_event.dart';
export 'parent_exams_state.dart';

class ParentExamsBloc extends Bloc<ParentExamsEvent, ParentExamsState> {
  ParentExamsBloc() : super(ParentExamsInitial()) {
    on<ParentExamsStarted>((event, emit) {});
  }
}
