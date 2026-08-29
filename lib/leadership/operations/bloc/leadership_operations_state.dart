import 'package:equatable/equatable.dart';

sealed class LeadershipOperationsState extends Equatable {
  const LeadershipOperationsState();
  @override
  List<Object?> get props => [];
}

class LeadershipOperationsInitial extends LeadershipOperationsState {}
