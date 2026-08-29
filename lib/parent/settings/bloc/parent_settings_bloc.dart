import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_settings_event.dart';
import 'parent_settings_state.dart';

export 'parent_settings_event.dart';
export 'parent_settings_state.dart';

class ParentSettingsBloc extends Bloc<ParentSettingsEvent, ParentSettingsState> {
  ParentSettingsBloc() : super(ParentSettingsInitial()) {
    on<ParentSettingsStarted>((event, emit) {});
  }
}
