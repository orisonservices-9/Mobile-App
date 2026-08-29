import 'package:equatable/equatable.dart';

sealed class LeadershipTransportEvent extends Equatable {
  const LeadershipTransportEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipTransportStarted extends LeadershipTransportEvent {}
