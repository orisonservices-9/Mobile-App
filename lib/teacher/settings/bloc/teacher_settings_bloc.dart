import 'package:flutter_bloc/flutter_bloc.dart';
import 'teacher_settings_event.dart';
import 'teacher_settings_state.dart';

export 'teacher_settings_event.dart';
export 'teacher_settings_state.dart';

class TeacherSettingsBloc extends Bloc<TeacherSettingsEvent, TeacherSettingsState> {
  TeacherSettingsBloc() : super(TeacherSettingsInitial()) {
    on<TeacherSettingsStarted>((event, emit) {});
  }
}
