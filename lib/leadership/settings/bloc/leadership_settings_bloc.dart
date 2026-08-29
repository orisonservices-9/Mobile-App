import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_settings_event.dart';
import 'leadership_settings_state.dart';

export 'leadership_settings_event.dart';
export 'leadership_settings_state.dart';

class LeadershipSettingsBloc extends Bloc<LeadershipSettingsEvent, LeadershipSettingsState> {
  LeadershipSettingsBloc() : super(LeadershipSettingsInitial()) {
    on<LeadershipSettingsStarted>((event, emit) {});
  }
}
