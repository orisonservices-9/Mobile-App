import 'package:equatable/equatable.dart';

sealed class LeadershipServiceEscalationsState extends Equatable {
  const LeadershipServiceEscalationsState();
  @override
  List<Object?> get props => [];
}

class LeadershipServiceEscalationsInitial extends LeadershipServiceEscalationsState {}
