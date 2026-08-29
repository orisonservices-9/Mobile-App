import 'package:equatable/equatable.dart';

sealed class TeacherClassesState extends Equatable {
  const TeacherClassesState();
  @override
  List<Object?> get props => [];
}

class TeacherClassesInitial extends TeacherClassesState {}
