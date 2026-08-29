import 'package:equatable/equatable.dart';

sealed class ParentAttendanceState extends Equatable {
  const ParentAttendanceState();
  @override
  List<Object?> get props => [];
}

class ParentAttendanceInitial extends ParentAttendanceState {}
