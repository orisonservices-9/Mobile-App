import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_homework_event.dart';
import 'parent_homework_state.dart';

export 'parent_homework_event.dart';
export 'parent_homework_state.dart';

class ParentHomeworkBloc extends Bloc<ParentHomeworkEvent, ParentHomeworkState> {
  ParentHomeworkBloc() : super(ParentHomeworkInitial()) {
    on<ParentHomeworkStarted>((event, emit) {});
  }
}
