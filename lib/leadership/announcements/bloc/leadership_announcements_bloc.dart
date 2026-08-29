import 'package:flutter_bloc/flutter_bloc.dart';
import 'leadership_announcements_event.dart';
import 'leadership_announcements_state.dart';

export 'leadership_announcements_event.dart';
export 'leadership_announcements_state.dart';

class LeadershipAnnouncementsBloc extends Bloc<LeadershipAnnouncementsEvent, LeadershipAnnouncementsState> {
  LeadershipAnnouncementsBloc() : super(LeadershipAnnouncementsInitial()) {
    on<LeadershipAnnouncementsStarted>((event, emit) {});
  }
}
