import 'package:equatable/equatable.dart';

sealed class ParentHallTicketsState extends Equatable {
  const ParentHallTicketsState();
  @override
  List<Object?> get props => [];
}

class ParentHallTicketsInitial extends ParentHallTicketsState {}
