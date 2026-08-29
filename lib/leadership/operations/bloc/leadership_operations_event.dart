import 'package:equatable/equatable.dart';

sealed class LeadershipOperationsEvent extends Equatable {
  const LeadershipOperationsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipOperationsStarted extends LeadershipOperationsEvent {}
