import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orison_parent_app/core/data/repositories/orison_repository.dart';
import 'package:orison_parent_app/leadership/core/models/leadership_models.dart';
import 'leadership_event.dart';
import 'leadership_state.dart';

export 'leadership_event.dart';
export 'leadership_state.dart';

class LeadershipBloc extends Bloc<LeadershipEvent, LeadershipState> {
  LeadershipBloc(this.repository) : super(LeadershipInitial()) {
    on<LeadershipLoaded>((event, emit) async {
      emit(LeadershipLoading());
      try {
        emit(
            LeadershipReady(await repository.loadLeadershipHome(event.userId)));
      } catch (_) {
        emit(const LeadershipFailure('Unable to load leadership workspace.'));
      }
    });

    on<LeadershipApprovalDecided>((event, emit) async {
      final current = state;
      if (current is! LeadershipReady) return;
      final saved = await repository.decideLeadershipApproval(
        event.approvalId,
        event.decision,
      );
      if (!saved) {
        emit(current.copyWith(message: 'Approval could not be updated.'));
        return;
      }
      emit(current.copyWith(
        data: current.data.copyWith(
          approvals: current.data.approvals
              .map((item) => item.id == event.approvalId
                  ? item.copyWith(status: event.decision)
                  : item)
              .toList(),
        ),
        message: 'Request ${event.decision.toLowerCase()}',
      ));
    });

    on<LeadershipAlertResolved>((event, emit) async {
      final current = state;
      if (current is! LeadershipReady) return;
      final saved = await repository.resolveLeadershipAlert(event.alertId);
      if (!saved) return;
      emit(current.copyWith(
        data: current.data.copyWith(
          alerts: current.data.alerts
              .map((item) => item.id == event.alertId
                  ? item.copyWith(resolved: true)
                  : item)
              .toList(),
        ),
        message: 'Leadership action marked resolved',
      ));
    });

    on<LeadershipAnnouncementPublished>((event, emit) async {
      final current = state;
      if (current is! LeadershipReady) return;
      final saved = await repository.publishLeadershipAnnouncement(
        event.title,
        event.audience,
      );
      emit(current.copyWith(
        message: saved
            ? 'Announcement published to ${event.audience}'
            : 'Announcement could not be published.',
      ));
    });
  }

  final OrisonRepository repository;
}
