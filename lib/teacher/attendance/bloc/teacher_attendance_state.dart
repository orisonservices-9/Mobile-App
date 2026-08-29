import 'package:equatable/equatable.dart';

sealed class TeacherAttendanceState extends Equatable {
  const TeacherAttendanceState();
  @override
  List<Object?> get props => [];
}

class TeacherAttendanceInitial extends TeacherAttendanceState {}
