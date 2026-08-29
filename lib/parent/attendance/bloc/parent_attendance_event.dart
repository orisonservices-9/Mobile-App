import 'package:equatable/equatable.dart';

sealed class ParentAttendanceEvent extends Equatable {
  const ParentAttendanceEvent();
  @override
  List<Object?> get props => [];
}

class ParentAttendanceStarted extends ParentAttendanceEvent {}
