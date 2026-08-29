import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_home_event.dart';
import 'teacher_home_state.dart';

export 'teacher_home_event.dart';
export 'teacher_home_state.dart';

class TeacherHomeBloc extends Bloc<TeacherHomeEvent, TeacherHomeState> {
  TeacherHomeBloc() : super(TeacherHomeInitial()) {
    on<TeacherHomeStarted>((event, emit) {});
  }
}
