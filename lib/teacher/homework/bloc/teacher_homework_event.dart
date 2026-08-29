import 'package:equatable/equatable.dart';

sealed class TeacherHomeworkEvent extends Equatable {
  const TeacherHomeworkEvent();
  @override
  List<Object?> get props => [];
}

class TeacherHomeworkStarted extends TeacherHomeworkEvent {}
