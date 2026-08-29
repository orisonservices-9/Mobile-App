import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_notices_event.dart';
import 'teacher_notices_state.dart';

export 'teacher_notices_event.dart';
export 'teacher_notices_state.dart';

class TeacherNoticesBloc extends Bloc<TeacherNoticesEvent, TeacherNoticesState> {
  TeacherNoticesBloc() : super(TeacherNoticesInitial()) {
    on<TeacherNoticesStarted>((event, emit) {});
  }
}
