import 'package:equatable/equatable.dart';

sealed class LeadershipReportsEvent extends Equatable {
  const LeadershipReportsEvent();
  @override
  List<Object?> get props => [];
}

class LeadershipReportsStarted extends LeadershipReportsEvent {}
