import 'package:equatable/equatable.dart';

sealed class TeacherStudentInsightsEvent extends Equatable {
  const TeacherStudentInsightsEvent();
  @override
  List<Object?> get props => [];
}

class TeacherStudentInsightsStarted extends TeacherStudentInsightsEvent {}
