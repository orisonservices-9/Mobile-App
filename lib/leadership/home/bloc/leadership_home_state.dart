import 'package:equatable/equatable.dart';

sealed class LeadershipHomeState extends Equatable {
  const LeadershipHomeState();
  @override
  List<Object?> get props => [];
}

class LeadershipHomeInitial extends LeadershipHomeState {}
