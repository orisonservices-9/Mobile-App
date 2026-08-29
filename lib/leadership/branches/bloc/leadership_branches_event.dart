import 'package:equatable/equatable.dart';

sealed class LeadershipBranchesEvent extends Equatable {
  const LeadershipBranchesEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipBranchesStarted extends LeadershipBranchesEvent {}
