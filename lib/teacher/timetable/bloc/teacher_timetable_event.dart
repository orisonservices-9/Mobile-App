import 'package:equatable/equatable.dart';

sealed class TeacherTimetableEvent extends Equatable {
  const TeacherTimetableEvent();
  @override
  List<Object?> get props => [];
}

class TeacherTimetableStarted extends TeacherTimetableEvent {}
