import 'package:equatable/equatable.dart';

sealed class TeacherMarksEvent extends Equatable {
  const TeacherMarksEvent();
  @override
  List<Object?> get props => [];
}

class TeacherMarksStarted extends TeacherMarksEvent {}
