import 'package:equatable/equatable.dart';

sealed class TeacherMarksState extends Equatable {
  const TeacherMarksState();
  @override
  List<Object?> get props => [];
}

class TeacherMarksInitial extends TeacherMarksState {}
