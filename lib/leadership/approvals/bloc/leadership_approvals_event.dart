import 'package:equatable/equatable.dart';

sealed class LeadershipApprovalsEvent extends Equatable {
  const LeadershipApprovalsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipApprovalsStarted extends LeadershipApprovalsEvent {}
