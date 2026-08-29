import 'package:equatable/equatable.dart';

sealed class TeacherTasksEvent extends Equatable {
  const TeacherTasksEvent();
  @override
  List<Object?> get props => [];
}

class TeacherTasksStarted extends TeacherTasksEvent {}
