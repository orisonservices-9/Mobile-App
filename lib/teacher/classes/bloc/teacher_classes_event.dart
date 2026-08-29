import 'package:equatable/equatable.dart';

sealed class TeacherClassesEvent extends Equatable {
  const TeacherClassesEvent();
  @override
  List<Object?> get props => [];
}

class TeacherClassesStarted extends TeacherClassesEvent {}
