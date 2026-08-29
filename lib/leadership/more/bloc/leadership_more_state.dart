import 'package:equatable/equatable.dart';

sealed class LeadershipMoreState extends Equatable {
  const LeadershipMoreState();
  @override
  List<Object?> get props => [];
}

class LeadershipMoreInitial extends LeadershipMoreState {}
