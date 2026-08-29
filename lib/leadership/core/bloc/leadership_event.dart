import 'package:equatable/equatable.dart';

sealed class LeadershipEvent extends Equatable {
  const LeadershipEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipLoaded extends LeadershipEvent {
  const LeadershipLoaded(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

class LeadershipApprovalDecided extends LeadershipEvent {
  const LeadershipApprovalDecided(this.approvalId, this.decision);
  final String approvalId;
  final String decision;
  @override
  List<Object?> get props => [approvalId, decision];
}

class LeadershipAlertResolved extends LeadershipEvent {
  const LeadershipAlertResolved(this.alertId);
  final String alertId;
  @override
  List<Object?> get props => [alertId];
}

class LeadershipAnnouncementPublished extends LeadershipEvent {
  const LeadershipAnnouncementPublished(this.title, this.audience);
  final String title;
  final String audience;
  @override
  List<Object?> get props => [title, audience];
}
