import 'package:equatable/equatable.dart';

sealed class TeacherHomeState extends Equatable {
  const TeacherHomeState();
  @override
  List<Object?> get props => [];
}

class TeacherHomeInitial extends TeacherHomeState {}
