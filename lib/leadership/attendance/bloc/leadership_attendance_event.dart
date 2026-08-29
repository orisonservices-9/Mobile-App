import 'package:equatable/equatable.dart';

sealed class LeadershipAttendanceEvent extends Equatable {
  const LeadershipAttendanceEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipAttendanceStarted extends LeadershipAttendanceEvent {}
