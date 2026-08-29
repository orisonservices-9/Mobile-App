import 'package:equatable/equatable.dart';

sealed class TeacherTimetableState extends Equatable {
  const TeacherTimetableState();
  @override
  List<Object?> get props => [];
}

class TeacherTimetableInitial extends TeacherTimetableState {}
