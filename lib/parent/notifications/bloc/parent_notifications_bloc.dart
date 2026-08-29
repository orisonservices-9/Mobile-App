import 'package:flutter_bloc/flutter_bloc.dart';
import 'parent_notifications_event.dart';
import 'parent_notifications_state.dart';

export 'parent_notifications_event.dart';
export 'parent_notifications_state.dart';

class ParentNotificationsBloc extends Bloc<ParentNotificationsEvent, ParentNotificationsState> {
  ParentNotificationsBloc() : super(ParentNotificationsInitial()) {
    on<ParentNotificationsStarted>((event, emit) {});
  }
}
