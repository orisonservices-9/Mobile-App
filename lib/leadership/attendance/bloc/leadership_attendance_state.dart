import 'package:equatable/equatable.dart';

sealed class LeadershipAttendanceState extends Equatable {
  const LeadershipAttendanceState();
  @override
  List<Object?> get props => [];
}

class LeadershipAttendanceInitial extends LeadershipAttendanceState {}
