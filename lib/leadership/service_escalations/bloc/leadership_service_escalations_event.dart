import 'package:equatable/equatable.dart';

sealed class LeadershipServiceEscalationsEvent extends Equatable {
  const LeadershipServiceEscalationsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipServiceEscalationsStarted extends LeadershipServiceEscalationsEvent {}
