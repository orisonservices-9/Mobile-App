import 'package:equatable/equatable.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';

sealed class ParentState extends Equatable {
  const ParentState();
  @override
  List<Object?> get props => [];
}

class ParentInitial extends ParentState {}

class ParentLoading extends ParentState {}

class ParentReady extends ParentState {
  const ParentReady(this.data, {this.selectedStudent = 0, this.message});
  final ParentSnapshot data;
  final int selectedStudent;
  final String? message;
  Student get student => data.students[selectedStudent];
  ParentReady copyWith(
          {ParentSnapshot? data, int? selectedStudent, String? message}) =>
      ParentReady(data ?? this.data,
          selectedStudent: selectedStudent ?? this.selectedStudent,
          message: message);
  @override
  List<Object?> get props => [data, selectedStudent, message];
}

class ParentFailure extends ParentState {
  const ParentFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
