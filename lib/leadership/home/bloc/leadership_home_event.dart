import 'package:equatable/equatable.dart';

sealed class LeadershipHomeEvent extends Equatable {
  const LeadershipHomeEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipHomeStarted extends LeadershipHomeEvent {}
