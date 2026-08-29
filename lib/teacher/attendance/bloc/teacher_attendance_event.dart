import 'package:equatable/equatable.dart';

sealed class TeacherAttendanceEvent extends Equatable {
  const TeacherAttendanceEvent();
  @override
  List<Object?> get props => [];
}

class TeacherAttendanceStarted extends TeacherAttendanceEvent {}
