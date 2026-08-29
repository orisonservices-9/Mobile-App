import 'package:equatable/equatable.dart';

sealed class ParentHallTicketsEvent extends Equatable {
  const ParentHallTicketsEvent();
  @override
  List<Object?> get props => [];
}

class ParentHallTicketsStarted extends ParentHallTicketsEvent {}
