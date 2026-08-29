import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_student_insights_event.dart';
import 'teacher_student_insights_state.dart';

export 'teacher_student_insights_event.dart';
export 'teacher_student_insights_state.dart';

class TeacherStudentInsightsBloc extends Bloc<TeacherStudentInsightsEvent, TeacherStudentInsightsState> {
  TeacherStudentInsightsBloc() : super(TeacherStudentInsightsInitial()) {
    on<TeacherStudentInsightsStarted>((event, emit) {});
  }
}
