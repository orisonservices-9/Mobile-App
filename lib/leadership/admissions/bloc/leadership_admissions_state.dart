import 'package:equatable/equatable.dart';

sealed class LeadershipAdmissionsState extends Equatable {
  const LeadershipAdmissionsState();
  @override
  List<Object?> get props => [];
}

class LeadershipAdmissionsInitial extends LeadershipAdmissionsState {}
