import 'package:equatable/equatable.dart';

sealed class LeadershipFinanceEvent extends Equatable {
  const LeadershipFinanceEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipFinanceStarted extends LeadershipFinanceEvent {}
