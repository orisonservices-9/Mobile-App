import 'package:equatable/equatable.dart';

sealed class LeadershipAlertsState extends Equatable {
  const LeadershipAlertsState();
  @override
  List<Object?> get props => [];
}

class LeadershipAlertsInitial extends LeadershipAlertsState {}
