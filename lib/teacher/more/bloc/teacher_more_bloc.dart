import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_more_event.dart';
import 'teacher_more_state.dart';

export 'teacher_more_event.dart';
export 'teacher_more_state.dart';

class TeacherMoreBloc extends Bloc<TeacherMoreEvent, TeacherMoreState> {
  TeacherMoreBloc() : super(TeacherMoreInitial()) {
    on<TeacherMoreStarted>((event, emit) {});
  }
}
