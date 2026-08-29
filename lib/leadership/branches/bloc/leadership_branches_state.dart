import 'package:equatable/equatable.dart';

sealed class LeadershipBranchesState extends Equatable {
  const LeadershipBranchesState();
  @override
  List<Object?> get props => [];
}

class LeadershipBranchesInitial extends LeadershipBranchesState {}
