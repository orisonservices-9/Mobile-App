import 'package:equatable/equatable.dart';

sealed class LeadershipAcademicsEvent extends Equatable {
  const LeadershipAcademicsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipAcademicsStarted extends LeadershipAcademicsEvent {}
