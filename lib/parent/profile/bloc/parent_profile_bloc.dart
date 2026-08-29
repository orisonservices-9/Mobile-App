import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_profile_event.dart';
import 'parent_profile_state.dart';

export 'parent_profile_event.dart';
export 'parent_profile_state.dart';

class ParentProfileBloc extends Bloc<ParentProfileEvent, ParentProfileState> {
  ParentProfileBloc() : super(ParentProfileInitial()) {
    on<ParentProfileStarted>((event, emit) {});
  }
}
