import 'package:equatable/equatable.dart';

sealed class LeadershipFinanceState extends Equatable {
  const LeadershipFinanceState();
  @override
  List<Object?> get props => [];
}

class LeadershipFinanceInitial extends LeadershipFinanceState {}
