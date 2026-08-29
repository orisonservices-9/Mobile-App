import 'package:equatable/equatable.dart';

sealed class TeacherNoticesState extends Equatable {
  const TeacherNoticesState();
  @override
  List<Object?> get props => [];
}

class TeacherNoticesInitial extends TeacherNoticesState {}
