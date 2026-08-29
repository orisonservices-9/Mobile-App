import 'package:equatable/equatable.dart';

sealed class ParentTimetableEvent extends Equatable {
  const ParentTimetableEvent();
  @override
  List<Object?> get props => [];
}

class ParentTimetableStarted extends ParentTimetableEvent {}
