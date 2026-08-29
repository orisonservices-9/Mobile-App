import 'package:equatable/equatable.dart';

sealed class TeacherHomeEvent extends Equatable {
  const TeacherHomeEvent();
  @override
  List<Object?> get props => [];
}

class TeacherHomeStarted extends TeacherHomeEvent {}
