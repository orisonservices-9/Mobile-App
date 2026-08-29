import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_classes_event.dart';
import 'teacher_classes_state.dart';

export 'teacher_classes_event.dart';
export 'teacher_classes_state.dart';

class TeacherClassesBloc extends Bloc<TeacherClassesEvent, TeacherClassesState> {
  TeacherClassesBloc() : super(TeacherClassesInitial()) {
    on<TeacherClassesStarted>((event, emit) {});
  }
}
