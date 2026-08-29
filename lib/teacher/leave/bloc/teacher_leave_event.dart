import 'package:equatable/equatable.dart';

sealed class TeacherLeaveEvent extends Equatable {
  const TeacherLeaveEvent();
  @override
  List<Object?> get props => [];
}

class TeacherLeaveStarted extends TeacherLeaveEvent {}
