import 'package:equatable/equatable.dart';

sealed class TeacherLessonPlansState extends Equatable {
  const TeacherLessonPlansState();
  @override
  List<Object?> get props => [];
}

class TeacherLessonPlansInitial extends TeacherLessonPlansState {}
