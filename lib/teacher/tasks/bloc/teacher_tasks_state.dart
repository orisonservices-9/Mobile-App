import 'package:equatable/equatable.dart';

sealed class TeacherTasksState extends Equatable {
  const TeacherTasksState();
  @override
  List<Object?> get props => [];
}

class TeacherTasksInitial extends TeacherTasksState {}
