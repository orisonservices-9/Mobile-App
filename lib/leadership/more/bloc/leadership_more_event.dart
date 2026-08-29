import 'package:equatable/equatable.dart';

sealed class LeadershipMoreEvent extends Equatable {
  const LeadershipMoreEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipMoreStarted extends LeadershipMoreEvent {}
