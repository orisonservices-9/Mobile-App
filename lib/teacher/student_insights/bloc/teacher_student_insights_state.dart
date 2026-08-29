import 'package:equatable/equatable.dart';

sealed class TeacherStudentInsightsState extends Equatable {
  const TeacherStudentInsightsState();
  @override
  List<Object?> get props => [];
}

class TeacherStudentInsightsInitial extends TeacherStudentInsightsState {}
