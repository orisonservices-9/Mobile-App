import 'package:equatable/equatable.dart';

sealed class TeacherMoreState extends Equatable {
  const TeacherMoreState();
  @override
  List<Object?> get props => [];
}

class TeacherMoreInitial extends TeacherMoreState {}
