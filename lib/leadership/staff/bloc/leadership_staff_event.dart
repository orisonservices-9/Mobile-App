import 'package:equatable/equatable.dart';

sealed class LeadershipStaffEvent extends Equatable {
  const LeadershipStaffEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipStaffStarted extends LeadershipStaffEvent {}
