import 'package:equatable/equatable.dart';

sealed class LeadershipAcademicsState extends Equatable {
  const LeadershipAcademicsState();
  @override
  List<Object?> get props => [];
}

class LeadershipAcademicsInitial extends LeadershipAcademicsState {}
