import 'package:equatable/equatable.dart';

sealed class LeadershipReportsState extends Equatable {
  const LeadershipReportsState();
  @override
  List<Object?> get props => [];
}

class LeadershipReportsInitial extends LeadershipReportsState {}
