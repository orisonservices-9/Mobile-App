import 'package:equatable/equatable.dart';

sealed class TeacherLessonPlansEvent extends Equatable {
  const TeacherLessonPlansEvent();
  @override
  List<Object?> get props => [];
}

class TeacherLessonPlansStarted extends TeacherLessonPlansEvent {}
