import 'package:equatable/equatable.dart';

sealed class TeacherHomeworkState extends Equatable {
  const TeacherHomeworkState();
  @override
  List<Object?> get props => [];
}

class TeacherHomeworkInitial extends TeacherHomeworkState {}
