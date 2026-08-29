import 'package:equatable/equatable.dart';

sealed class LeadershipCalendarEvent extends Equatable {
  const LeadershipCalendarEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipCalendarStarted extends LeadershipCalendarEvent {}
