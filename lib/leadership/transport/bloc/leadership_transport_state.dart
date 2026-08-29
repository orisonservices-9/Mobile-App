import 'package:equatable/equatable.dart';

sealed class LeadershipTransportState extends Equatable {
  const LeadershipTransportState();
  @override
  List<Object?> get props => [];
}

class LeadershipTransportInitial extends LeadershipTransportState {}
