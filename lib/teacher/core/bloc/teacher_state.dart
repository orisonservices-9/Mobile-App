import 'package:equatable/equatable.dart';
import 'package:orison_parent_app/teacher/core/models/teacher_models.dart';

sealed class TeacherState extends Equatable {
  const TeacherState();

  @override
  List<Object?> get props => [];
}

class TeacherInitial extends TeacherState {}

class TeacherLoading extends TeacherState {}

class TeacherReady extends TeacherState {
  const TeacherReady(this.data, {this.message});
  final TeacherSnapshot data;
  final String? message;

  TeacherReady copyWith({TeacherSnapshot? data, String? message}) =>
      TeacherReady(data ?? this.data, message: message);

  @override
  List<Object?> get props => [data, message];
}

class TeacherFailure extends TeacherState {
  const TeacherFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
