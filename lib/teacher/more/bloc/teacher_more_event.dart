import 'package:equatable/equatable.dart';

sealed class TeacherMoreEvent extends Equatable {
  const TeacherMoreEvent();
  @override
  List<Object?> get props => [];
}

class TeacherMoreStarted extends TeacherMoreEvent {}
