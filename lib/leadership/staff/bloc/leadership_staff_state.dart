import 'package:equatable/equatable.dart';

sealed class LeadershipStaffState extends Equatable {
  const LeadershipStaffState();
  @override
  List<Object?> get props => [];
}

class LeadershipStaffInitial extends LeadershipStaffState {}
