import 'package:equatable/equatable.dart';

sealed class LeadershipInsightsState extends Equatable {
  const LeadershipInsightsState();
  @override
  List<Object?> get props => [];
}

class LeadershipInsightsInitial extends LeadershipInsightsState {}
