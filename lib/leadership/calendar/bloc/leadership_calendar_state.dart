import 'package:equatable/equatable.dart';

sealed class LeadershipCalendarState extends Equatable {
  const LeadershipCalendarState();
  @override
  List<Object?> get props => [];
}

class LeadershipCalendarInitial extends LeadershipCalendarState {}
