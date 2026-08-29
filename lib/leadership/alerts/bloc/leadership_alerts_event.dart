import 'package:equatable/equatable.dart';

sealed class LeadershipAlertsEvent extends Equatable {
  const LeadershipAlertsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipAlertsStarted extends LeadershipAlertsEvent {}
