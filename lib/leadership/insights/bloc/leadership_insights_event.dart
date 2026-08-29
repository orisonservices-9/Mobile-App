import 'package:equatable/equatable.dart';

sealed class LeadershipInsightsEvent extends Equatable {
  const LeadershipInsightsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipInsightsStarted extends LeadershipInsightsEvent {}
