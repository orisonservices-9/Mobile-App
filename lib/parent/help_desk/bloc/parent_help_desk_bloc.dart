import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_help_desk_event.dart';
import 'parent_help_desk_state.dart';

export 'parent_help_desk_event.dart';
export 'parent_help_desk_state.dart';

class ParentHelpDeskBloc extends Bloc<ParentHelpDeskEvent, ParentHelpDeskState> {
  ParentHelpDeskBloc() : super(ParentHelpDeskInitial()) {
    on<ParentHelpDeskStarted>((event, emit) {});
  }
}
