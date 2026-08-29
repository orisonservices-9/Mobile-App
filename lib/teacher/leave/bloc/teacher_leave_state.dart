import 'package:equatable/equatable.dart';

sealed class TeacherLeaveState extends Equatable {
  const TeacherLeaveState();
  @override
  List<Object?> get props => [];
}

class TeacherLeaveInitial extends TeacherLeaveState {}
