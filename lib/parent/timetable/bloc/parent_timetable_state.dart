import 'package:equatable/equatable.dart';

sealed class ParentTimetableState extends Equatable {
  const ParentTimetableState();
  @override
  List<Object?> get props => [];
}

class ParentTimetableInitial extends ParentTimetableState {}
