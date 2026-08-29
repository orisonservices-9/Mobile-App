import 'package:equatable/equatable.dart';

sealed class ParentAcademicsState extends Equatable {
  const ParentAcademicsState();
  @override
  List<Object?> get props => [];
}

class ParentAcademicsInitial extends ParentAcademicsState {}
