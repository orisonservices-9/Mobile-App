import 'package:equatable/equatable.dart';

sealed class LeadershipApprovalsState extends Equatable {
  const LeadershipApprovalsState();
  @override
  List<Object?> get props => [];
}

class LeadershipApprovalsInitial extends LeadershipApprovalsState {}
