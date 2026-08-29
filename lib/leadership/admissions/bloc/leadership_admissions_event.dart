import 'package:equatable/equatable.dart';

sealed class LeadershipAdmissionsEvent extends Equatable {
  const LeadershipAdmissionsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipAdmissionsStarted extends LeadershipAdmissionsEvent {}
