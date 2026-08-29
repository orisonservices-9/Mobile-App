import 'package:equatable/equatable.dart';

sealed class ParentLeaveState extends Equatable {
  const ParentLeaveState();
  @override
  List<Object?> get props => [];
}

class ParentLeaveInitial extends ParentLeaveState {}
